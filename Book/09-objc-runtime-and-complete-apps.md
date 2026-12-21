# Chapter 9: Dynamic Objective-C Runtime (`OBJC`) & Complete App Walkthroughs
> Part III: Building Complete Native iOS Apps — Calling any Apple SDK class at runtime, handle memory management, and building complete apps from scratch

What if you want an iOS or Foundation API that doesn't have a dedicated Shmorth vocabulary yet — say `NSUUID`, `NSDateFormatter`, `NSProcessInfo`, `UIColor`, `NSJSONSerialization`, or `UIApplication`?

Instead of recompiling Swift code in Xcode, iSHMORTH's **`OBJC`** vocabulary bridges directly into Apple's **Objective-C Runtime** (`NSClassFromString`, `sel_registerName`, `method_getImplementation`), letting you instantiate classes, invoke class and instance methods, traverse `NSArray` and `NSDictionary` trees, read/write Key-Value Coding (`KVC`) properties, box `CGPoint`/`CGSize`/`CGRect` structs, and even synthesize Objective-C `@convention(block)` closures from pure Shmorth!

---

## 9.1 How `OBJC` Handles & Dispatch Work

1. **Opaque `Int64` Handles (`ShmorthObjCStore`):** Whenever an `OBJC` word looks up a class, boxes a value, or calls a method returning an Objective-C `id`, `ShmorthObjCStore` retains that `AnyObject` in a dictionary and pushes a positive `Int64` **`handle`** (`1`, `2`, `3`, ...) onto the Data Stack. A `nil` pointer or failed lookup always pushes **`0`**.
2. **Inspecting & Freeing Handles (`RELEASE`, `CLEAR`, `COUNT`):** Because handles are strongly retained until released, free temporary objects with `RELEASE ( handle -- )` or wipe all handles at the end of a transaction with `CLEAR ( -- )`. Open **`...` → `Inspector` → `OBJC Handles`** anytime to inspect every retained object live!
3. **Choosing the Right `SEND*` Word:** Because C's ABI passes integers, `double`s, object pointers, and `void` returns in different CPU registers, pick the `SEND*` word matching the selector's argument count and return type:

| Return Type | 0 Args | 1 `(id)` Arg | 2 `(id,id)` Args | 3 `(id,id,id)` Args | 1 `NSInteger` Arg | 1 `double` Arg |
| --- | --- | --- | --- | --- | --- | --- |
| **`id` (`handle`)** | `SEND0` | `SEND1` | `SEND2` | `SEND3` | — | — |
| **`NSInteger` / `BOOL` (`n`)** | `SEND-INT0` | — | — | — | `SEND-INT1` | — |
| **`double` / `CGFloat` (`f`)** | `SEND-REAL0` | — | — | — | — | `SEND-REAL1` |
| **`void` (no push)** | `SEND-VOID0` | `SEND-VOID1` | `SEND-VOID2` | — | `SEND-INT-VOID1` | `SEND-REAL-VOID1` |

### Recipe 1: Generating Fresh RFC-4122 UUIDs via `NSUUID`

```forth
ALSO STRING ALSO OBJC

: NEW-UUID ( -- cstr )
    S" NSUUID" CLASS            \ class handle
    DUP S" UUID" SEND0          \ [NSUUID UUID] -> instance handle
    DUP S" UUIDString" SEND0    \ [uuid UUIDString] -> NSString handle
    DUP NS->STR                 \ unbox to Shmorth cstr (copied into ring buffer!)
    >R RELEASE RELEASE RELEASE R> ;

NEW-UUID TYPE CR
COUNT . CR                      \ 0 leaked handles!

PREVIOUS PREVIOUS
```

### Recipe 2: Building & Querying Foundation Dictionaries, KVC & Block Callbacks

Look how `OBJC`'s `STR->NS`, `INT->NS`, `SEND0`, `DICT-SET`, `DICT-GET`, and `MAKE-BLOCK0` drive Foundation collections and Objective-C block callbacks directly from Shmorth:

```forth
ALSO STRING ALSO OBJC

\ 1. Build and query an NSMutableDictionary
S" NSMutableDictionary" CLASS S" dictionary" SEND0 CONSTANT dict
S" Ada Lovelace" STR->NS CONSTANT name-ns
1815 INT->NS CONSTANT year-ns

dict S" author" name-ns DICT-SET
dict S" year"   year-ns DICT-SET

dict S" author" DICT-GET NS->STR TYPE CR     \ Ada Lovelace
dict S" year"   DICT-GET NS->INT . CR        \ 1815

\ 2. Objective-C Block Trampoline (() -> Void)
S" .\" Hello from an Objective-C @convention(block)!\" CR" MAKE-BLOCK0 CONSTANT blk
blk CALL-BLOCK0

CLEAR   \ releases dict, name-ns, year-ns, blk in one shot!
PREVIOUS PREVIOUS
```

---

## 9.2 Architecting Complete Apps from Scratch

How does an experienced Shmorth developer structure a complete, maintainable iOS application? Every well-built Shmorth app follows a clean **5-Layer Architecture**:

```text
+-------------------------------------------------------------------+
| Layer 5: Boot & Presentation  (CLEAR, build UI tree, init, SHOW)  |
+-------------------------------------------------------------------+
| Layer 4: Event Callbacks      (ON-ADD, ON-TOGGLE, ON-FETCH — 0 net|
|                                stack effect, trigger HAPTIC+VIEW) |
+-------------------------------------------------------------------+
| Layer 3: View Refresh Words   (REFRESH-UI: query state -> format  |
|                                into scratch buffers -> SET-TEXT)  |
+-------------------------------------------------------------------+
| Layer 2: Domain & Persistence (SQLITE / DEFAULTS / NET / FLOAT    |
|                                pure business logic words)         |
+-------------------------------------------------------------------+
| Layer 1: Vocabularies, Buffers & State Variables (CREATE, VARIABLE|
+-------------------------------------------------------------------+
```

Why in this exact bottom-up order? Because in Shmorth (just like C without forward declarations), **every word calls words defined earlier in the file**!
1. Declare `ALSO ...` vocabularies, scratch `CREATE ... ALLOT` buffers, state `VARIABLE`s, and widget-ID `VARIABLE`s at the top.
2. Write pure domain & storage words (`LOAD-STATE`, `SAVE-ITEM`, `CALC-TOTAL`).
3. Write `REFRESH-UI` (which reads widget-ID `VARIABLE`s via `@` — even before those IDs are populated at boot!).
4. Write event handlers (`: ON-ADD ... REFRESH-UI ;`).
5. At the bottom of the file, `CLEAR` the canvas, build the UI tree (storing returned widget IDs into your `VARIABLE`s with `DUP my-id !`), call `REFRESH-UI` once to populate initial values, and call `SHOW`!

---

## 9.3 Walkthrough 1: Reactive Finance App (Live Tip & Split Calculator)

Let's apply the 5-Layer pattern to build a zero-button-required, real-time bill splitter where typing in the text field *or* dragging either slider recalculates everything instantly:

```forth
\ === Layer 1: Vocabularies, Buffers & Widget IDs ===
ALSO STRING ALSO FLOAT ALSO HAPTIC ALSO UI

CREATE fmt-buf 128 ALLOT
VARIABLE bill-id
VARIABLE tip-id
VARIABLE split-id
VARIABLE summary-id

\ === Layer 2: Pure Math Helpers ===
: ROUND-INT-F ( r -- r_int )
    5 S>F 10 S>F F/ F+ F>S S>F ;

: READ-BILL ( -- fbill )
    bill-id @ GET-TEXT STRREAL 0= IF DROP 0 S>F THEN ;

\ === Layer 3: View Refresh ===
: REFRESH-BILL ( -- )
    READ-BILL                           \ ( bill )
    DUP tip-id @ GET-VAL 100 S>F F/ F*  \ ( bill tip )
    F+                                  \ ( total )
    split-id @ GET-VAL ROUND-INT-F
    DUP 1 S>F F< IF DROP 1 S>F THEN     \ ( total people )
    F/                                  \ ( per_person )
    S" Each Person Pays: $%.2f" fmt-buf FSTRFORM
    summary-id @ SWAP SET-TEXT ;

\ === Layer 4: Event Callbacks ===
: ON-RESET ( -- )
    bill-id @ S" " SET-TEXT
    tip-id @ 18 S>F SET-VAL
    split-id @ 2 S>F SET-VAL
    LIGHT REFRESH-BILL ;

\ === Layer 5: UI Construction & Boot ===
CLEAR
S" Quick Split" TITLE

VSTACK
    S" Bill & Tip Splitter" HEADER DROP
    S" Enter bill (e.g. 64.50)" FIELD DUP bill-id !
        S" REFRESH-BILL" FIELD-ACTION
    S" Tip %" 0 S>F 35 S>F 18 S>F SLIDER DUP tip-id !
        S" REFRESH-BILL" SLIDER-ACTION
    S" People" 1 S>F 10 S>F 2 S>F SLIDER DUP split-id !
        S" REFRESH-BILL" SLIDER-ACTION
    DIVIDER
    S" Each Person Pays: $0.00" HEADER DUP summary-id !
        S" accent" SET-FG
    S" Reset Defaults" S" ON-RESET" BUTTON DROP
END

REFRESH-BILL
SHOW
```

---

## 9.4 Walkthrough 2: Multi-Tab Persistent Tracker (`TABVIEW` + `DEFAULTS` + `CHART` + `NOTIFY`)

When building an app with multiple tabs and secondary sheets (like `StarterFiles/habit-tracker.sth`), notice two architectural best practices:
1. **Persist every user action immediately in `DEFAULTS` (or `SQLITE`)** so force-quitting or re-launching from a Home Screen shortcut restores exact progress!
2. **Scope `ALSO CHART ... PREVIOUS` and `ALSO NOTIFY ... PREVIOUS`** strictly around the single callback words that invoke them so `CLEAR`, `TITLE`, `SHOW`, and `AFTER` never collide with `UI` or `TIMER`.

```forth
ALSO STRING ALSO FLOAT ALSO DEFAULTS ALSO HAPTIC ALSO UI

CREATE buf 128 ALLOT
VARIABLE cups-id
VARIABLE prog-id

: GET-CUPS ( -- n )
    S" demo_cups" DUP EXISTS? IF GET-INT ELSE DROP 0 THEN ;

: REFRESH-HYDRATION ( -- )
    GET-CUPS
    prog-id @ OVER S>F SET-PROGRESS ;

: ON-STEP-CUPS ( -- )
    S" demo_cups" cups-id @ GET-INT SET-INT
    SELECT REFRESH-HYDRATION ;

ALSO CHART
: SHOW-HYDRATION-CHART ( -- )
    CLEAR
    S" Hydration Today" TITLE
    S"Logged" GET-CUPS S>F BAR
    S"Goal"   8 S>F BAR
    SHOW ;
PREVIOUS

CLEAR
S" Hydration" TITLE
TABVIEW
    VSTACK
        S" Daily Water" HEADER DROP
        S" Goal: 8 cups" GET-CUPS S>F 8 S>F PROGRESS DUP prog-id ! DROP
        S" Cups" 0 16 GET-CUPS S" ON-STEP-CUPS" STEPPER DUP cups-id ! DROP
    END
    VSTACK
        S" Analytics" HEADER DROP
        S" Open Swift Chart" S" SHOW-HYDRATION-CHART" BUTTON DROP
    END
END
REFRESH-HYDRATION
SHOW
```

---

## 9.5 Walkthrough 3: Multi-File SQLite + Cloud Sync Project & Home Screen Deployment

As your app grows beyond ~150 lines, split it into a clean multi-file folder inside the **Explorer** sidebar:

```text
Documents/
├── task-pro/
│   ├── db.sth          \ SQLITE schema, CRUD queries, SQL escaping helpers
│   ├── sync.sth        \ NET async fetch/quote inspiration & SHARE export
│   └── app.sth         \ UI layout, callbacks, INCLUDEs db.sth & sync.sth
```

In `task-pro/app.sth`:
```forth
INCLUDE task-pro/db.sth
INCLUDE task-pro/sync.sth
\ ... build UI and SHOW ...
```

When `task-pro/app.sth` is ready to ship onto your iPhone or iPad Home Screen:
1. Tap **`Reset & Run`** once to verify it starts cleanly on a fresh VM with zero stack residue (`<0>`).
2. Tap **`Add to Home Screen` (`plus.app`)** in the editor toolbar.
3. Copy `ishmorth://run?file=task-pro/app.sth` (or pick **Launch Shmorth App** in Shortcuts), tap **Add to Home Screen**, choose an icon and title, and tap **Add**. You now have a native SwiftUI + SQLite iOS app written 100% in Shmorth!
