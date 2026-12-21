# Chapter 6: Declarative & Reactive Native UIs (`UI` Vocabulary)
> Part III: Building Complete Native iOS Apps — Node IDs, layout containers, interactive controls, live state mutation, alerts, and SwiftUI view modifiers

With iSHMORTH's **`UI`** vocabulary, you don't draw fake pixels or HTML approximations — your Shmorth words construct **real native SwiftUI views** (`VStack`, `TabView`, `NavigationLink`, `Form`, `List`, `Slider`, `Stepper`, `Picker`, `DatePicker`, `ColorPicker`, `Gauge`, `ProgressView`, `AsyncImage`, and more) backed by an `@MainActor` `ObservableObject` view tree (`ShmorthUIStore`).

---

## 6.1 How the Shmorth SwiftUI Engine Works

Every `UI` app follows a simple four-part lifecycle:

1. **Reset & Title (`CLEAR`, `TITLE`):** Start with `CLEAR` to wipe any previous nodes, open containers, and styles, then set the navigation bar title with `S" My App" TITLE`.
2. **Construct Containers & Controls:**
   - **Container openers** (`VSTACK`, `HSTACK`, `ZSTACK`, `SCROLL`, `HSCROLL`, `FORM`, `LIST`, `TABVIEW`, `SECTION`, `DISCLOSURE`, `MENU`, `NAV-LINK`) push a new container frame onto an internal container stack. Every widget created afterward becomes a child of that container until **`END`** pops and closes it!
   - **Control constructors** (`HEADER`, `TEXT`, `BUTTON`, `FIELD`, `TOGGLE`, `SLIDER`, `STEPPER`, `PICKER`, ...) append a node to the currently open container (or root view if none is open) and **push that node's unique `Int64` `id` (`1`, `2`, `3`, ...) onto the Data Stack**.
3. **Wire Reactive Callbacks (`xt` execution tokens):** Interactive controls accept an **execution token (`xt`)** — obtained via `' HANDLER` at top level, `['] HANDLER` inside `: ... ;`, or `:NONAME ... ;` inline (`0` for no callback). Whenever the user taps a button, slides a slider, flips a toggle, or submits a text field, iSHMORTH executes that `xt` directly on the main thread with zero runtime parsing overhead!
4. **Present (`SHOW`):** `SHOW` opens the SwiftUI Canvas sheet (note: when launched via **Launch in App Window** or a Home Screen `ishmorth://run?file=...` shortcut, your UI is already full-screen!).

Let's see the entire reactive loop in a clean 26-line counter app (note that scratch buffers like `fmt-buf` are always allocated once at top level outside colon definitions so `HERE` never grows on button taps):

```forth
ALSO STRING ALSO FLOAT ALSO UI

CREATE fmt-buf 64 ALLOT
VARIABLE count  0 count !
VARIABLE lbl-id

: REFRESH ( -- )
    count @ S" Count: %lld" fmt-buf STRFORM
    lbl-id @ SWAP SET-TEXT ;

: INC-COUNT ( -- ) 1 count +! REFRESH ;
: DEC-COUNT ( -- ) -1 count +! REFRESH ;
: RST-COUNT ( -- ) 0 count !  REFRESH ;

CLEAR
S" Counter" TITLE

VSTACK
    S" Live SwiftUI Counter" HEADER DROP
    S" Count: 0" TEXT DUP lbl-id !
        28 S>F SET-FONT-SIZE
    HSTACK
        S" -1"    ' DEC-COUNT BUTTON DROP
        S" Reset" ' RST-COUNT BUTTON DROP
        S" +1"    ' INC-COUNT BUTTON DROP
    END
END

SHOW
```

Look at lines 20–21:
`S" Count: 0" TEXT DUP lbl-id !`
`    28 S>F SET-FONT-SIZE`
Because `TEXT` pushed its node `id`, `DUP lbl-id !` saved a copy in `lbl-id` while leaving the original `id` on the stack for `28 S>F SET-FONT-SIZE` to consume!

---

## 6.2 Layout Containers & Multi-Screen Navigation

Every container word opens a nested child scope that **must be closed with `END`**. Containers do **not** push an `id` onto the Data Stack, so your stack stays completely clean across layout blocks!

| Container Opener | Stack Effect | SwiftUI Equivalent & Behavior |
| --- | --- | --- |
| `VSTACK` | `( -- )` | Vertical stack (`VStack(alignment: .leading, spacing: 10)`) |
| `HSTACK` | `( -- )` | Horizontal row (`HStack(alignment: .center, spacing: 10)`) |
| `ZSTACK` | `( -- )` | Layered depth stack (`ZStack`, later children drawn on top) |
| `SCROLL` | `( -- )` | Vertical `ScrollView` |
| `HSCROLL` | `( -- )` | Horizontal `ScrollView(.horizontal)` (great for pill/card carousels!) |
| `FORM` | `( -- )` | Grouped iOS settings `Form` (`minHeight: 220`) |
| `LIST` | `( -- )` | Inset-grouped `List` (`minHeight: 220`) |
| `SECTION` | `( title -- )` | Labeled `Section(title)` (ideal inside `FORM` or `LIST`) |
| `DISCLOSURE` | `( title flag -- )` | Collapsible `DisclosureGroup` (`flag = -1` starts expanded, `0` collapsed) |
| `TABVIEW` | `( -- )` | Bottom-bar `TabView` — each direct child becomes `"Tab 1"`, `"Tab 2"`, etc.! |
| `NAV-LINK` | `( title -- )` | `NavigationLink(title)` that pushes a **new detail screen** containing its children! |
| `MENU` | `( title -- )` | Pull-down `Menu(title)` (place `BUTTON` children inside!) |
| `END` | `( -- )` | Closes the innermost open container |

Plus two non-container layout primitives (neither needs `END` nor pushes an `id`!):
- `SPACER ( -- )`: Flexible space that expands along a `VSTACK` or `HSTACK` (e.g., `HSTACK S" Left" TEXT DROP SPACER S" Right" TEXT DROP END`).
- `DIVIDER ( -- )`: Hairline separator rule.

### Multi-Tab + Multi-Screen App Skeleton (`TABVIEW` + `NAV-LINK` + `MENU`)

```forth
ALSO STRING ALSO HAPTIC ALSO UI

CLEAR
S" Multi-Screen Demo" TITLE

TABVIEW
    \ --- Tab 1: Home with Navigation Push & Dropdown Menu ---
    VSTACK
        HSTACK
            S" Home" HEADER DROP
            SPACER
            S" Actions" MENU
                S" Light Haptic"   ' LIGHT   BUTTON DROP
                S" Success Haptic" ' SUCCESS BUTTON DROP
            END
        END
        DIVIDER
        S" Open Account Details" NAV-LINK
            S" Account Details" HEADER DROP
            S" This entire detail screen was pushed via NAV-LINK!" TEXT DROP
        END
    END

    \ --- Tab 2: Grouped Settings Form ---
    FORM
        S" Preferences" SECTION
            S" Notifications" -1 TOGGLE DROP
            S" Sound Effects"  0 TOGGLE DROP
        END
    END
END

SHOW
```

---

## 6.3 Complete Tour of `UI` Controls

Every control constructor below **pushes its `id` (`Int64`)** onto the Data Stack.

### Display & Media Views

- `HEADER ( cstr -- id )`: Bold `.headline` heading label (sized cleanly for both compact iPhone and wide iPad/Mac layouts).
- `TEXT ( cstr -- id )`: Standard `.subheadline` text label (wraps multi-line strings containing `\n` automatically!).
- `LABEL ( title sf-symbol -- id )`: Paired text + SF Symbol (`SwiftUI.Label`, e.g., `S" Wi-Fi" S" wifi" LABEL`).
- `ICON ( sf-symbol -- id )`: Standalone SF Symbol icon (`S" bolt.fill" ICON`).
- `SHAPE ( kind fw fh color -- id )`: Filled vector shape (`kind` is `"rect"`, `"round"`/`"rounded"`, `"circle"`, `"capsule"`, or `"ellipse"`). Pass `0 S>F` for width or height to let it flex!
- `IMAGE-URL ( url -- id )`: Asynchronous remote image loader (`AsyncImage`) with automatic loading spinner.
- `LINK ( label url -- id )`: Tappable external browser/deep-link button.
- `PROGRESS ( label fval ftotal -- id )`: Determinate progress bar (e.g., `S" Upload" 35 S>F 100 S>F PROGRESS`).
- `SPINNER ( label -- id )`: Indeterminate spinning activity indicator.
- `GAUGE ( label fmin fmax fval -- id )`: Native SwiftUI `Gauge` meter.

### Interactive Input Controls

| Control Word | Stack Effect | How `xt` Callback & State Reading Work |
| --- | --- | --- |
| `BUTTON` | `( label xt -- id )` | Compact `.borderedProminent` button executing `xt` on tap (`' WORD`, `['] WORD`, or `:NONAME ... ;`; `0` = no-op). |
| `TOGGLE` | `( label flag -- id )` | Initial state `-1`/`0`. Attach callback with `TOGGLE-ACTION ( id xt -- )`. Read/write with `GET-FLAG` / `SET-FLAG`. |
| `SLIDER` | `( label fmin fmax fval -- id )` | Shows live value badge. Attach callback with `SLIDER-ACTION ( id xt -- )`. Read/write with `GET-VAL` / `SET-VAL`. |
| `FIELD` | `( placeholder -- id )` | Single-line rounded text field. Attach submit callback with `FIELD-ACTION ( id xt -- )`. Read/write with `GET-TEXT` / `SET-TEXT`. |
| `SECURE-FIELD` | `( placeholder -- id )` | Masked password input. Attach submit callback with `FIELD-ACTION`. Read/write with `GET-TEXT` / `SET-TEXT`. |
| `TEXT-EDITOR` | `( initialText -- id )` | Multi-line scrollable text editor (`minHeight: 88`). Read/write with `GET-TEXT` / `SET-TEXT`. |
| `STEPPER` | `( label min max val xt -- id )` | Integer `+`/`-` stepper (`xt` can be `0` for none). Read/write with `GET-INT` / `SET-INT`. |
| `PICKER` | `( label csvOptions idx xt -- id )` | Comma-separated options (e.g. `S" Low,Medium,High"`), 0-based `idx`, callback `xt` (`0` for none). Read/write selected index with `GET-INT` / `SET-INT`. |
| `DATE-PICKER` | `( label xt -- id )` | Native calendar/time picker (`xt` or `0`). Read/write Unix epoch seconds (`double`) with `GET-DATE` / `SET-DATE`. |
| `COLOR-PICKER` | `( label hex xt -- id )` | System color wheel (`xt` or `0`)! Read selected `#RRGGBB` string with `GET-COLOR ( id -- hex )`. |

Plus modal alerts (pushes nothing):
- `ALERT ( title message -- )`: Presents a native SwiftUI `.alert` dialog over the Canvas with an **OK** button.

---

## 6.4 Reading, Mutating & Removing Live Nodes

You never have to tear down and rebuild the whole UI just to change a label, progress bar, or visibility flag! Mutate any node in place using its `id`:

| State Word | Stack Effect | Supported Node Types |
| --- | --- | --- |
| `GET-TEXT` / `SET-TEXT` | `( id -- cstr )` / `( id cstr -- )` | `TEXT`, `HEADER`, `BUTTON`, `FIELD`, `SECURE-FIELD`, `TEXT-EDITOR`, `TOGGLE` (`GET-TEXT` also reads `SLIDER` label) |
| `GET-FLAG` / `SET-FLAG` | `( id -- flag )` / `( id flag -- )` | `TOGGLE` (`-1` = on, `0` = off) |
| `GET-VAL` / `SET-VAL` | `( id -- fval )` / `( id fval -- )` | `SLIDER` (`double`) |
| `GET-INT` / `SET-INT` | `( id -- n )` / `( id n -- )` | `STEPPER` (current integer value, clamped to `[min, max]`) and `PICKER` (0-based selected index) |
| `GET-DATE` / `SET-DATE` | `( id -- fts )` / `( id fts -- )` | `DATE-PICKER` (Unix timestamp in seconds as `double`) |
| `GET-PROGRESS` / `SET-PROGRESS` | `( id -- fval )` / `( id fval -- )` | `PROGRESS` (`double`) |
| `GET-COLOR` | `( id -- hex )` | `COLOR-PICKER` (returns `#RRGGBB` C string) |
| `REMOVE-NODE` | `( id -- )` | Recursively deletes any node (and its style) from the live UI tree |

---

## 6.5 Colors & View Modifiers (`SET-*` and `TAP-ACTION`)

Every node ID (and even shapes, labels, icons, or fields!) can be styled with 16 declarative SwiftUI modifiers stored in `store.styles[id]`.

### Supported Color Names & Hex Codes

Anywhere a `UI` or `CANVAS` word asks for a `color` string, you can pass either:
- **Semantic / Named Colors (case-insensitive):** `"primary"`, `"secondary"`, `"accent"`, `"clear"`, `"red"`, `"green"`, `"blue"`, `"yellow"`, `"orange"`, `"purple"`, `"pink"`, `"teal"`, `"indigo"`, `"mint"`, `"cyan"`, `"brown"`, `"gray"` (or `"grey"`), `"black"`, `"white"`
- **24-bit RGB Hex Strings:** `"#RRGGBB"` or `"RRGGBB"` (for example, `S" #FF6B35"` or `S" #1E293B"`)

### Complete Modifier Pipeline (Applied in SwiftUI Order)

1. **Typography:** `SET-FONT-SIZE ( id fsize -- )` and `SET-BOLD ( id flag -- )`
2. **Foreground:** `SET-FG ( id color -- )`
3. **Padding & Frame:** `SET-PAD ( id fpoints -- )` and `SET-FRAME ( id fw fh -- )`
4. **Background & Corners:** `SET-BG ( id color -- )` and `SET-RADIUS ( id fpoints -- )`
5. **Visibility & Interactivity:** `SET-OPACITY ( id falpha -- )`, `SET-HIDDEN ( id flag -- )`, `SET-DISABLED ( id flag -- )`
6. **Border & Drop Shadow:** `SET-BORDER ( id color fwidth -- )` and `SET-SHADOW ( id color fradius fx fy -- )`
7. **2D Transforms:** `SET-ROTATE ( id fdegrees -- )`, `SET-SCALE ( id fscale -- )`, `SET-OFFSET ( id fx fy -- )`
8. **Custom Tap Gesture:** `TAP-ACTION ( id xt -- )` (makes *any* text, icon, shape, or image tappable; pass `0` to clear!)

```forth
ALSO STRING ALSO FLOAT ALSO HAPTIC ALSO UI

CLEAR
S" Styled Card" TITLE

S" Tap This Badge!" TEXT
    DUP 20 S>F SET-FONT-SIZE
    DUP -1 SET-BOLD
    DUP S" white" SET-FG
    DUP 16 S>F SET-PAD
    DUP S" #4F46E5" SET-BG
    DUP 14 S>F SET-RADIUS
    DUP S" #818CF8" 2 S>F SET-BORDER
    DUP S" black" 8 S>F 0 S>F 4 S>F SET-SHADOW
    :NONAME MEDIUM  S" Tapped!" S" Custom TAP-ACTION works on any node." ALERT ; TAP-ACTION

SHOW
```
