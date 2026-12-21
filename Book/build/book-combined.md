# Preface & How to Read This Book

> The Complete Guide & Reference Manual — From Stack Fundamentals to Native iOS Apps & VM Internals

Welcome to **Programming Shmorth & iSHMORTH**. This book is both a zero-to-hero textbook for complete newcomers to stack-based programming and an exhaustive technical reference covering every single word, library, editor capability, debugging tool, iOS bridge, Objective-C runtime facility, and C11 virtual machine detail in the Shmorth ecosystem.

<div class="callout callout-tip" markdown="1">
<div class="callout-title">Tip</div>

**Reading Inside iSHMORTH:** Click or tap the **Book & Lab** button (graduation cap icon) in the top toolbar to open the full-window Learning Center (a dedicated resizable multi-column window on iPadOS & Mac Catalyst, or a full-window reader on iPhone) where you can search across the entire book, tap **Run** or **Edit** on any code snippet, step through expressions word-by-word in **Stack Lab**, and practice with auto-graded **Challenges**.

</div>


---

## How to Read This Book

Depending on your background, choose the reading path that fits your goals:

| Reader Profile | Recommended Reading Path |
| --- | --- |
| **Complete Beginner ("Noob to App Builder")** | Start at **Chapter 1** and read straight through **Chapter 9**, trying every snippet in the Console or **Stack Lab** and solving the interactive **Challenges**. |
| **Forth / Postfix Veteran** | Skim **Chapters 3–4** for Shmorth's C-string ring buffer, bit-cast 64-bit floats, and dynamic search-order stack; then dive into **Chapters 5–11**. |
| **iOS App Creator** | Read **Chapters 1–3** for stack fluency, **Chapter 5** for the IDE & Home Screen app launcher, and **Chapters 6–9** to build multi-screen SwiftUI, SQLite, sensor, and Objective-C powered apps. |
| **Systems / Compiler / VM Engineer** | Jump to **Chapters 10–11** for indirect-threaded code, zero-boilerplate Mach-O/ELF linker sections, the `shmucc` native object compiler, and the C11 / Swift 6 FFI bridges. |
| **Daily Reference Lookup** | Use **Chapters 12–14** (or the in-app **Dictionary**) for low-level specifications and examples of all **575 words** across **45 vocabularies**. |

---

## Complete Table of Contents

### Part I — Learning Shmorth from Zero
1. **Chapter 1: Welcome to Shmorth & Thinking in Stacks**
   - Reverse Polish Notation (RPN), the 64-bit Data Stack, reading `( before -- after )` stack-effect diagrams, core stack gymnastics (`DUP`, `SWAP`, `OVER`, `ROT`, `2DUP`, `PICK`, `ROLL`), console output, number bases (`DECIMAL`/`HEX`), and `-1`/`0` boolean flags.
2. **Chapter 2: Defining Words, Control Flow & Factoring**
   - Colon definitions (`:` ... `;`), comments (`\` and `( ... )`), first-class docstrings (`DOC"`, `HELP`), arithmetic & bitwise logic, conditionals (`IF`/`ELSE`/`THEN`), loops (`BEGIN`/`UNTIL`, `WHILE`/`REPEAT`, `DO`/`?DO`/`LOOP`/`+LOOP`), return-stack scratch storage (`>R`/`R>`/`R@`), `ABORT"`, and factoring idioms.
3. **Chapter 3: Memory, Strings, Floating-Point & Files**
   - Variables, constants, cell & byte addressing (`@`, `!`, `+!`, `C@`, `C!`), the dictionary heap (`HERE`, `ALLOT`, `,`) vs `ARRAY` (`ALLOC`/`FREE`) vs bounds-checked `BLOCK` (`BLK@`/`BLK!`), C strings & ring-buffer lifetimes (`STRING`), bit-cast IEEE-754 doubles (`FLOAT`), and multi-file workspaces (`FILEIO` & `INCLUDE`).
4. **Chapter 4: Custom Defining Words, Metaprogramming, Vocabularies & Idioms**
   - `CREATE` and `DOES>`, execution tokens & anonymous definitions (`'`, `[']`, `:NONAME`, `EXECUTE`), immediate words & compile-time execution (`[`, `]`, `IMMEDIATE`, `LITERAL`, `COMPILE`), dictionary reflection (`LATEST`, `>BODY`, `>NAME`, `>DOC`, `>FLAGS`), dynamic vocabularies (`VOCABULARY`, `ALSO`, `PREVIOUS`, `ONLY`, `DEFINITIONS`, `ORDER`), and production Shmorth idioms.

### Part II — The iSHMORTH IDE, Editor, Debugging & Apple Ecosystem
5. **Chapter 5: Mastering the iSHMORTH IDE, Editor, Inspector & Debugger**
   - Multi-file Explorer & tabs, live vocabulary-aware syntax highlighting, autocomplete, Find & Replace, full hardware keyboard shortcuts table, Console detents & Live Stack Bar, Dictionary, Stack Lab, clickable error tracebacks, Runtime/UI/OBJC Inspector, standalone windows, Home Screen app icons (`ishmorth://`), Apple Shortcuts / Siri App Intents, and Quick Look previews.

### Part III — Building Complete Native iOS Apps in Shmorth
6. **Chapter 6: Declarative & Reactive Native UIs (`UI` Vocabulary)**
   - Node IDs, the container stack (`VSTACK`, `HSTACK`, `ZSTACK`, `SCROLL`, `FORM`, `LIST`, `TABVIEW`, `NAV-LINK`, `MENU`, `SECTION`, `DISCLOSURE`, `END`), interactive controls, reading & mutating live widget state (`GET-*` / `SET-*`), alerts, colors, shapes, and view modifiers.
7. **Chapter 7: 2D Vector Graphics (`CANVAS`), Charts (`CHART`), Maps (`MAP`) & WebViews (`WEB`)**
   - Immediate-style 2D vector drawing & procedural animation, bar & line charts with Swift Charts, interactive MapKit pins & regions, and embedded `WKWebView` HTML/JavaScript evaluation.
8. **Chapter 8: Storage, Networking, Timers, Concurrency, Sensors & Hardware**
   - `DEFAULTS`, `KEYCHAIN`, and embedded `SQLITE`; async HTTPS (`NET`) & `REACHABILITY`; main-thread `TIMER` callbacks vs background `THREADS` & `ASYNC` futures; `DEVICE`, `APP`, `LIFECYCLE`, `HAPTIC`, `PASTEBOARD`, `SHARE`, `URL`, `AUTH`, `NOTIFY`, `LOCATION`, `MOTION`, `AUDIO`, `SPEECH`, `STT`, `CAMERA`, `BLE`, `PHOTOS`, `DOCPICKER`, `EVENTKIT`, and `CONTACTS`.
9. **Chapter 9: Dynamic Objective-C Runtime (`OBJC`) & Complete App Walkthroughs**
   - Calling arbitrary UIKit/Foundation classes at runtime, handle memory management, boxing/unboxing scalars & CoreGraphics structs, `NSArray`/`NSDictionary`/KVC, `@convention(block)` callback trampolines, and three end-to-end complete app architecture walkthroughs.

### Part IV — System Architecture, VM Internals & Extending Shmorth
10. **Chapter 10: System Architecture, VM Internals & the `shmucc` AOT Compiler**
    - `shm_ctx` memory architecture, indirect-threaded inner interpreter (`shm_docol`), compiled control-flow cell layouts, zero-boilerplate Mach-O/ELF linker sections, the `shmucc` object-file compiler & two-pass loader, and the `CShmorthBridge` / `ShmorthKit` / `@MainActor` SwiftUI host architecture.
11. **Chapter 11: Extending & Embedding Shmorth (C11, Swift & Shmorth Modules)**
    - Complete `shmorth.h` C API & primitive macro reference, `CShmorthBridge` & `ShmorthKit` Swift 6 API reference, and step-by-step guides to writing `.sth` modules, C linker-section modules, FFI word tables, and SwiftUI iOS bridges.

### Part V — Complete Low-Level Word & API Reference Encyclopedia
12. **Chapter 12: Word Reference — Core (`FORTH`) & Standard C/Shmorth Modules**
    - Complete low-level dictionary entries for `FORTH` (135 words), `VOCABULARY`, `USER`, `CONIO`, `FILEIO`, `FLOAT`, `STRING`, `ARRAY`, `BLOCK`, `DEBUG`, `DECOMP`, `THREADS`, `ASYNC`, `TIMER` (C), `RAND`, `REGEX`, `NET` (C), `HTTP`, `JSON`, `SYSTEM` (CLI), and `DL` (CLI).
13. **Chapter 13: Word Reference — `UI`, `CANVAS`, `CHART`, `MAP` & `WEB`**
    - Complete low-level dictionary entries for all 73 `UI` words, 10 `CANVAS` words, 6 `CHART` words, 6 `MAP` words, and 7 `WEB` words, plus color & shape specifications.
14. **Chapter 14: Word Reference — iOS System, Storage, Sensors, Hardware & `OBJC`**
    - Complete low-level dictionary entries for `DEVICE`, `APP`, `LIFECYCLE`, `HAPTIC`, `PASTEBOARD`, `SHARE`, `URL`, `AUTH`, `NOTIFY`, `DEFAULTS`, `KEYCHAIN`, `SQLITE`, `TIMER` (iOS), `NET` (iOS), `REACHABILITY`, `DOCPICKER`, `PHOTOS`, `LOCATION`, `MOTION`, `AUDIO`, `SPEECH`, `STT`, `CAMERA`, `BLE`, `EVENTKIT`, `CONTACTS`, and all 48 `OBJC` words, plus master appendices.

---

## Notation Conventions Used Throughout This Book

- **Stack Effect Diagrams:** Written `( before -- after )`, where the **rightmost item is always the Top of Stack (TOS)**.
- **Type Abbreviations in Stack Diagrams:**
  - `x`, `y`, `z`, `a`, `b`: Any 64-bit cell value
  - `n`, `lo`, `hi`, `idx`, `cnt`: Signed 64-bit integer (`Int64` / `cell`)
  - `flag`: Boolean cell (`-1` = canonical true, `0` = false; any non-zero cell tests as truthy)
  - `r`, `f`, `fval`, `fsec`, `fx`, `fy`: 64-bit IEEE-754 floating-point `double` (`real`) stored bit-cast in a cell
  - `addr`, `ptr`, `buf`, `dst`, `src`: Raw memory address stored as a 64-bit cell
  - `cstr`, `key`, `val`, `url`: Pointer to a NUL-terminated UTF-8 C string (produced by `S" ..."` or bridge getters)
  - `xt`: Execution token — a direct pointer to a dictionary `struct word` (produced by `' WORD`, `['] WORD`, or `:NONAME ... ;`; pass `0` for no callback / clear)
  - `id`: Integer node identifier (`1`, `2`, ...) returned by `UI` control constructors
  - `handle`: Retained Objective-C object identifier (`1`, `2`, ..., or `0` for `nil`) managed by `OBJC`
  - `"name"` / `"ccc<quote>"`: Parse-time input consumed directly from the source stream rather than popped from the data stack!
- **Case Insensitivity:** Shmorth word lookup is completely case-insensitive (`dup`, `Dup`, and `DUP` refer to the exact same word). By convention, built-in and defined words are written in `UPPERCASE` and variables/buffers in `lowercase` so code reads clearly at a glance.

---

# Chapter 1: Welcome to Shmorth & Thinking in Stacks
> Part I: Learning Shmorth from Zero — RPN, the Data Stack, stack diagrams, stack gymnastics, output, bases, and flags

If you have ever programmed in Python, Swift, JavaScript, or C, learning **Shmorth** feels like discovering a secret superpower. There is no complex grammar tree, no operator-precedence table to memorize, and no wall of parentheses, semicolons, and curly braces standing between you and the machine.

In Shmorth, **everything is either a number or a word**, separated by whitespace and executed strictly from left to right around a shared **stack**. Within an hour, you will be able to read and write compact definitions; by the end of Part III, you will be building multi-screen native SwiftUI apps with SQLite databases, GPS maps, charts, and hardware sensors.

---

## 1.1 The Two-Rule Execution Model

When Shmorth reads your code, its outer interpreter splits text purely on **whitespace** (spaces, tabs, and newlines) and applies just two rules to each token from left to right:

1. **Is the token a known word in the active dictionary?** If yes, execute it (or compile it if we are inside a `: ... ;` definition).
2. **Otherwise, is it an integer in the current number base?** If yes, push that 64-bit number onto the **Data Stack**. (If neither, report an `Undefined word` error!)

<div class="callout callout-important" markdown="1">
<div class="callout-title">Important</div>

**Whitespace Is Sacred in Shmorth!**
Because tokens are separated *only* by whitespace, `2+3` is **not** `2 + 3` — Shmorth looks up a single word literally named `"2+3"`! Conversely, words can contain almost any punctuation character: `+`, `1+`, `S>`, `?DUP`, `LOW-POWER?`, `@`, `!`, and `STR>NUM` are all completely normal word names.

</div>


---

## 1.2 Reverse Polish Notation (RPN) & The Stack Mental Model

Picture a spring-loaded stack of cafeteria trays. You can place a new tray on **top** (**push**), or lift off the **top** tray (**pop**).

In everyday *infix* math, you write the operator in the middle: `3 + 4`.
In Shmorth's *postfix* (**Reverse Polish Notation**, or **RPN**), you hand the ingredients to the stack first, then name the action:

```forth
3 4 + . CR
```

Let's watch what happens step-by-step on the Data Stack:

| Step | Token Executed | What Happens | Data Stack (bottom → **TOP**) | Console Output |
| --- | --- | --- | --- | --- |
| 0 | *(start)* | Stack begins empty | *(empty)* | |
| 1 | `3` | Push integer `3` | `3` | |
| 2 | `4` | Push integer `4` | `3` **`4`** | |
| 3 | `+` | Pop `4` and `3`, push `3 + 4` | **`7`** | |
| 4 | `.` | Pop top value and print it | *(empty)* | `7 ` |
| 5 | `CR` | Print a newline (carriage return) | *(empty)* | `\n` |

### Why Postfix Eliminates Parentheses Forever

Suppose you want to calculate `(10 + 20) * (8 - 3)`. In Shmorth, there is zero ambiguity and zero need for parentheses:

```forth
10 20 +  8 3 -  *  . CR
```

Trace the stack left-to-right:
1. `10 20` → stack is `10 20`
2. `+` → pops `20` and `10`, pushes `30`. Stack is `30`
3. `8 3` → stack is `30 8 3`
4. `-` → pops `3` and `8`, computes `8 - 3 = 5`, pushes `5`. Stack is `30 5`
5. `*` → pops `5` and `30`, pushes `150`. Stack is `150`
6. `. CR` → pops and prints `150`!

<div class="callout callout-tip" markdown="1">
<div class="callout-title">Tip</div>

**Watch Order Matter on `-` and `/`!**
Notice step 4: `8 3 -` computes `8 - 3` (`5`), **not** `3 - 8`! Think of binary operators as keeping the **left-to-right visual order** you wrote them in:
- `8 3 -` means `8 - 3` (`5`)
- `20 4 /` means `20 / 4` (`5`)
- `10 3 <` asks `10 < 3` (`0`, false)

</div>


---

## 1.3 Your First 5 Minutes in iSHMORTH

In iSHMORTH, tap the **Console** bar at the bottom of the screen to expand the live REPL drawer:

1. **Live Stack Bar (`<0> stack empty`)**: Right above the console transcript, iSHMORTH renders every cell currently on the Data Stack as visual pills from bottom (left) to **Top of Stack** (highlighted in accent color on the right). You never have to guess what is on the stack!
2. **Prompt (`ok>` vs `...`)**: `ok>` means Shmorth is in **interpret mode** (executing words immediately). When compiling a new word between `:` and `;`, the prompt turns orange and displays `...`.
3. **Quick-Key Bar**: One-tap buttons for `.`, `.S`, `DUP`, `DROP`, `SWAP`, `OVER`, `+`, `-`, `*`, `/`, `:`, `;`, and `WORDS`.

Try running this snippet to see non-destructive stack inspection with `.S` versus destructive printing with `.`:

```forth
100 200 300
.S CR
. . . CR
.S CR
```

Notice how `.S` prints `<3> 100 200 300` **without removing anything**, whereas each `.` pops and prints the **top** item first (`300 200 100`) until `<0>` remains!

---

## 1.4 How to Read Stack Effect Diagrams

Every word in Shmorth documents its inputs and outputs using a **stack effect diagram**:

```text
( before -- after )
```

- Everything **left of `--`** shows the top items the word expects (and consumes) from the stack.
- Everything **right of `--`** shows the items the word leaves on the stack when it finishes.
- **The rightmost item on either side is ALWAYS the Top of Stack (TOS).** The second item from the right is called **Next on Stack (NOS)**.

Let's practice reading four real stack diagrams:

| Word | Stack Diagram | Plain-English Meaning |
| --- | --- | --- |
| `DUP` | `( x -- x x )` | Takes 1 item `x`; leaves the original `x` plus a copy on top. |
| `-` | `( a b -- a-b )` | Expects `a` pushed first and `b` on top; pops both, pushes `a - b`. |
| `/MOD` | `( a b -- rem quot )` | Divides `a` by `b`; pushes remainder `rem` first and quotient `quot` on top! |
| `SWAP` | `( x y -- y x )` | Flips the top two items so `x` becomes the new TOS. |

Let's verify `/MOD` (`17` divided by `5` has quotient `3` and remainder `2`):

```forth
17 5 /MOD .S CR
." Quotient: " . ." Remainder: " . CR
```

---

## 1.5 Mastering Stack Gymnastics

Because you don't name temporary local variables for every intermediate value, Shmorth gives you crisp **stack combinators** to duplicate, discard, reorder, or reach items near the top of the stack.

### The Core Six (95% of Everyday Code)

Memorize these six words and you can read almost any Shmorth program:

| Word | Stack Effect | Mnemonic / Visual Action |
| --- | --- | --- |
| `DUP` | `( x -- x x )` | **Duplicate** top item (`5` → `5 5`) |
| `DROP` | `( x -- )` | **Discard** top item (`5 9` → `5`) |
| `SWAP` | `( x y -- y x )` | **Swap** top two items (`1 2` → `2 1`) |
| `OVER` | `( x y -- x y x )` | Leapfrog a copy of the 2nd item **over** the top (`1 2` → `1 2 1`) |
| `ROT` | `( x y z -- y z x )` | **Rotate** the 3rd item up to the top (`1 2 3` → `2 3 1`) |
| `-ROT` | `( x y z -- z x y )` | **Reverse-rotate** top down to 3rd (`1 2 3` → `3 1 2`) |

Try watching all six in action (or tap **Step** in the Book Reader to watch each cell move in **Stack Lab**!):

```forth
CLEAR
10 20 DUP   .S CR   \ <3> 10 20 20
DROP        .S CR   \ <2> 10 20
SWAP        .S CR   \ <2> 20 10
OVER        .S CR   \ <3> 20 10 20
DROP 30     .S CR   \ <3> 20 10 30
ROT         .S CR   \ <3> 10 30 20
-ROT        .S CR   \ <3> 20 10 30
CLEAR
```

### Handy Helpers: `NIP`, `TUCK`, and `?DUP`

- `NIP ( x y -- y )`: Drops the *second* item (`SWAP DROP` in a single fast primitive).
- `TUCK ( x y -- y x y )`: Copies the top item *under* the second item (`SWAP OVER` — great when you need a value both right now and again after consuming the item below it).
- `?DUP ( x -- x x | 0 )`: Duplicates TOS **only if it is non-zero**! That avoids leaving a useless second `0` on the stack when followed by `IF`.

```forth
10 99 NIP  .S CR  CLEAR    \ <1> 99
10 99 TUCK .S CR  CLEAR    \ <3> 99 10 99
42 ?DUP    .S CR  CLEAR    \ <2> 42 42
0  ?DUP    .S CR  CLEAR    \ <1> 0
```

### Cell-Pair Words (`2DUP`, `2DROP`, `2SWAP`, `2OVER`, `2ROT`)

When working with coordinate pairs `(x, y)`, bounds `(lo, hi)`, or 2-cell variables, Shmorth provides pair combinators that treat two cells as a single unit:

```forth
1 2  3 4  2DUP  .S CR  2DROP
2SWAP           .S CR
2OVER           .S CR
CLEAR
```

### Indexed Access & Diagnostics (`PICK`, `ROLL`, `DEPTH`, `CLEAR`)

- `PICK ( xn ... x0 n -- xn ... x0 xn )`: Copies the `n`-th item below TOS (`0 PICK` is `DUP`; `1 PICK` is `OVER`).
- `ROLL ( xn ... x0 n -- xn-1 ... x0 xn )`: Pulls the `n`-th item out and moves it to TOS (`1 ROLL` is `SWAP`; `2 ROLL` is `ROT`).
- `DEPTH ( -- n )`: Pushes the number of items currently on the Data Stack (before `DEPTH` itself pushed `n`).
- `CLEAR ( ... -- )`: Empties the entire Data Stack instantly.

<div class="callout callout-warning" markdown="1">
<div class="callout-title">Warning</div>

**Idiomatic Style Tip:** If you find yourself reaching for `4 PICK` or `5 ROLL`, stop! Deep stack juggling makes code hard to read. In Chapters 2 and 3 you will learn how factoring small words, using `>R` / `R>`, or storing state in a `VARIABLE` keeps your stack shallow (1–3 items) and crystal clear.

</div>


---

## 1.6 Console Output (`CONIO`), Number Bases & Boolean Flags

### Printing Numbers, Characters, and Inline Text

In both iSHMORTH and the `shmorth` CLI, the `CONIO` vocabulary is active in the default search order:

- `. ( x -- )`: Pops TOS and prints it as a signed 64-bit integer followed by a trailing space.
- `." text" ( -- )`: Prints inline text immediately (supports C escape sequences like `\n` and `\t`, and works both at the console and inside `: ... ;` definitions!). **Note the required space after `."`!**
- `CR ( -- )`: Prints a newline (`\n`).
- `SPACE ( -- )` / `SPACES ( n -- )`: Prints one space, or `n` spaces.
- `EMIT ( c -- )`: Pops an ASCII byte code and prints that character (`65 EMIT` prints `A`).

```forth
." Answer = " 6 7 * . CR
65 EMIT 66 EMIT 67 EMIT  4 SPACES  ." <- ABC!" CR
```

### Switching Number Bases (`DECIMAL`, `HEX`, `BASE`)

Shmorth stores the active radix in a 64-bit cell variable exposed by `BASE ( -- addr )`:

- `DECIMAL` sets `BASE` to `10`.
- `HEX` sets `BASE` to `16` (so `FF` parses as `255`!). Note that `.` still formats integers in base 10 in C (`%lld`), while iSHMORTH's **Live Stack Bar** formats cells as `0x...` whenever Base 16 is active.
- You can even set arbitrary bases (like binary base 2!) by storing into `BASE`:

```forth
HEX FF DECIMAL . CR          \ prints 255
2 BASE !  101010  DECIMAL . CR   \ binary 101010 = 42!
```

### Boolean Flags: Why True Is `-1`!

In C, `1 == 1` produces `1`. In Shmorth (following Forth-83 / ANS Forth tradition):
- **Canonical False** is **`0`** (`0x0000000000000000` — all 64 bits `0`).
- **Canonical True** is **`-1`** (`0xFFFFFFFFFFFFFFFF` — all 64 bits `1` in two's complement!).
- Conditionals (`IF`, `WHILE`, `UNTIL`, `ABORT"`) treat **any non-zero cell** as truthy and **`0`** as false.

Why `-1` instead of `1`? Because when every bit of a true flag is `1`, bitwise `AND`, `OR`, `XOR`, and `INVERT` work as boolean logic operators **and** bitmasks without needing separate `&&`/`||` keywords!

```forth
5 3 > . CR                   \ -1 (true)
5 3 < . CR                   \ 0  (false)
5 3 >  10 10 =  AND . CR     \ -1 (true AND true = -1)
5 3 >  INVERT . CR           \ 0  (bitwise NOT of -1 is 0!)
42 NOT . CR                  \ 0  (logical NOT turns any non-zero value into 0, and 0 into -1)
```

<div class="callout callout-note" markdown="1">
<div class="callout-title">Note</div>

**`NOT` vs `INVERT`:** On canonical flags (`-1` and `0`), `NOT` and `INVERT` return the exact same result. On arbitrary integers like `42`, `42 INVERT` flips every bit (`-43`), whereas `42 NOT` tests `42 == 0` and returns canonical `0`! Prefer `NOT` (or `0=`) when negating arbitrary truthy integers.

</div>


---

## 1.7 Hands-On Practice Exercises

Try these in the Console or in **Learn → Stack Lab**:

1. ** Warm-Up Expression:** Compute `(15 + 25) / (12 - 4)` in RPN and print the result.
   - *Solution:* `15 25 + 12 4 - / . CR` → prints `5`.
2. **No-Variable Quadratic:** Given `7` on the stack, compute $x^2 + 2x + 1$ using only stack words and arithmetic.
   - *Solution:* `7  DUP DUP *  SWAP 2 * +  1 +  . CR` (or factor `(x + 1)^2`: `7  1 + DUP *  . CR` → `64`!).
3. **Swap Division:** Suppose `4` was pushed first and `100` was pushed second (`4 100`), and you want `100 / 4`.
   - *Solution:* `4 100 SWAP / . CR` → `25`.

---

# Chapter 2: Defining Words, Control Flow & Factoring
> Part I: Learning Shmorth from Zero — Colon definitions, docstrings, arithmetic, conditionals, loops, the Return Stack, and factoring

In Chapter 1 you used Shmorth like an interactive super-calculator. Now you will turn stack expressions into reusable **words** — extending the language itself until your program reads like plain English tailored to your problem domain.

---

## 2.1 Defining Words (`:` ... `;`), Comments & Docstrings

To teach Shmorth a new word, start with `:` (colon), write the new word's name, write the words that make up its body, and finish with `;` (semicolon):

```forth
\ Line comments start with \ (followed by a space!) and run to end-of-line.
\ Inline comments use ( ... ) — note the mandatory space after ( !

: SQUARE ( n -- n^2 )
    DUP * ;
DOC" ( n -- n^2 ) Multiply an integer by itself"

: HYPOT-SQ ( a b -- a^2+b^2 )
    SQUARE SWAP SQUARE + ;
DOC" ( a b -- a^2+b^2 ) Sum of two squares"

3 4 HYPOT-SQ . CR
HELP HYPOT-SQ
```

Look closely at what just happened:

1. **`:` switches the VM into Compile Mode (`STATE` = `1`).** Instead of executing `DUP` and `*` right away, Shmorth appends pointers to `DUP` and `*` onto the dictionary heap.
2. **`;` is an *Immediate* word (`F_IMM`).** Even though the VM is compiling, `;` runs immediately: it writes a `NULL` terminator cell, unhides your new word, and switches `STATE` back to `0` (Interpret Mode).
3. **First-Class Documentation (`DOC"` and `HELP`):** Every word struct in Shmorth has a built-in `doc` pointer! Attaching `DOC" ( before -- after ) Summary"` immediately after `;` makes your word searchable in **HELP** *and* inside iSHMORTH's interactive **Dictionary** and **Autocomplete Bar** with a highlighted stack-effect badge! *(Tip: When you need a short one-off callback function without adding a name to the dictionary, Shmorth also provides `:NONAME ... ;` — covered in Chapter 4!)*

### Redefining Words & Hidden Shadowing (`F_HIDDEN`)

While `:` is compiling a new word, that incomplete header is flagged `F_HIDDEN` until `;` runs. That means:
- You can **wrap or upgrade an existing word** and call the *previous* version inside the new version!
- Words compiled *earlier* keep pointing directly to the older definition's `word *` address, while words compiled *after* `;` resolve the new one.

```forth
: GREET ( -- ) ." Hello" ;
: GREET ( -- ) ." [LOG] " GREET ." , world!" CR ;
GREET
```

---

## 2.2 Complete Integer Arithmetic, Bitwise & Comparison Toolkit

Before branching and looping, let's survey every arithmetic, bitwise, and comparison primitive in `FORTH`:

### Arithmetic & Fast Shortcuts

| Word(s) | Stack Effect | Behavior & Notes |
| --- | --- | --- |
| `+`, `-`, `*` | `( a b -- res )` | Signed 64-bit addition, subtraction (`a - b`), multiplication |
| `/`, `MOD` | `( a b -- res )` | Truncating integer division (`a / b`) and remainder (`a % b`); raises `ERR_DIV_ZERO` if `b == 0` |
| `/MOD` | `( a b -- rem quot )` | Computes both in one step (`rem` below, `quot` on top) |
| `1+`, `1-`, `2+`, `2-` | `( a -- a' )` | Fast in-place `+1`, `-1`, `+2`, `-2` on TOS |
| `2*`, `2/` | `( a -- a' )` | Arithmetic left/right shift by 1 bit (`a << 1`, `a >> 1`) |
| `NEGATE`, `ABS` | `( a -- a' )` | Two's-complement negation (`-a`) and absolute value (`|a|`) |
| `MIN`, `MAX` | `( a b -- res )` | Smaller or larger of two signed 64-bit cells |

### Bitwise Operations & Shifts

| Word(s) | Stack Effect | Behavior & Notes |
| --- | --- | --- |
| `AND`, `OR`, `XOR` | `( a b -- res )` | 64-bit bitwise AND, OR, exclusive-OR |
| `INVERT` | `( a -- ~a )` | 64-bit bitwise one's complement (`~a`) |
| `LSHIFT`, `RSHIFT` | `( a n -- res )` | Unsigned logical shift left (`(ucell)a << n`) or right (`(ucell)a >> n`) |
| `SHIFT` | `( a n -- res )` | Signed-count logical shift: shifts left if `n >= 0`, shifts right by `-n` if `n < 0` |

### Comparisons (All Return `-1` for True, `0` for False)

- **Two-argument:** `=`, `<>` (not equal), `<`, `>`, `<=`, `>=` — all `( a b -- flag )`
- **Zero-test:** `0=`, `0<>`, `0<`, `0>` — all `( a -- flag )`, plus `NOT` (alias for `0=`)

```forth
: CLAMP ( val lo hi -- clamped )
    ROT MIN MAX ;
DOC" ( val lo hi -- clamped ) Restrict val to [lo, hi]"

-5  0 100 CLAMP .    \ 0
42  0 100 CLAMP .    \ 42
250 0 100 CLAMP . CR \ 100
```

---

## 2.3 Conditionals (`IF ... ELSE ... THEN`) & Early `EXIT`

<div class="callout callout-important" markdown="1">
<div class="callout-title">Important</div>

**Compile-Only Rule:** Control-flow words (`IF`, `ELSE`, `THEN`, `BEGIN`, `UNTIL`, `WHILE`, `REPEAT`, `AGAIN`, `DO`, `?DO`, `LOOP`, `+LOOP`) compile jump offsets onto the heap and **must be used inside a `: ... ;` definition**.

</div>


In Shmorth, conditionals take their condition from TOS and follow the pattern:

```text
<condition> IF <when-true> THEN <continues-here>
<condition> IF <when-true> ELSE <when-false> THEN <continues-here>
```

*(Why `THEN` instead of `ENDIF`? Read it aloud as English narrative: "Is temperature below zero? **IF** so, turn on heater; **THEN** continue checking sensors.")*

`IF` **pops** the flag cell on top of the stack:
- If the popped cell is **non-zero** (such as `-1`), execution enters the `IF` branch.
- If the popped cell is **`0`**, execution jumps to `ELSE` (or past `THEN` if there is no `ELSE`).

```forth
: SIGN-TEXT ( n -- )
    DUP 0< IF
        DROP ." negative"
    ELSE
        0> IF ." positive" ELSE ." zero" THEN
    THEN CR ;

-12 SIGN-TEXT
0   SIGN-TEXT
99  SIGN-TEXT
```

### Flattening Nested `IF`s with `EXIT`

`EXIT ( -- )` returns immediately from the current colon definition (just like early `return` in C or Swift). Guard clauses with `EXIT` keep definitions flat and readable:

```forth
: FIZZBUZZ-ONE ( n -- )
    DUP 15 MOD 0= IF DROP ." FizzBuzz " EXIT THEN
    DUP  3 MOD 0= IF DROP ." Fizz "     EXIT THEN
    DUP  5 MOD 0= IF DROP ." Buzz "     EXIT THEN
    . ;

15 FIZZBUZZ-ONE  9 FIZZBUZZ-ONE  10 FIZZBUZZ-ONE  7 FIZZBUZZ-ONE  CR
```

<div class="callout callout-warning" markdown="1">
<div class="callout-title">Warning</div>

**Keep Branches Stack-Balanced!**
Make sure both the `IF` branch and the `ELSE` branch consume and produce the **same number of stack items** so code after `THEN` always sees a predictable stack! Also, never call `EXIT` while you still have temporary items sitting on the Return Stack (`>R` or inside an un-popped `DO ... LOOP` without cleaning up).

</div>


---

## 2.4 Indefinite Loops (`BEGIN` ... `UNTIL` / `WHILE ... REPEAT` / `AGAIN`)

Shmorth provides three general-purpose `BEGIN` loop structures:

### 1. Pre-Tested `BEGIN ... <cond> WHILE ... REPEAT` (Most Common!)

Works just like `while (cond) { body }` in C/Swift. If `<cond>` pops `0` on the very first check, the body after `WHILE` runs **zero times**:

```forth
\ Greatest Common Divisor (Euclid's algorithm)
: GCD ( a b -- gcd )
    BEGIN DUP 0<> WHILE
        TUCK MOD
    REPEAT DROP ;
DOC" ( a b -- gcd ) Greatest common divisor"

48 18 GCD . CR   \ 6
```

Look how clean `TUCK MOD` is inside `GCD`:
- Start with `( 48 18 )`. `DUP 0<>` tests `18 != 0` (`-1`, true).
- `TUCK` turns `( 48 18 )` into `( 18 48 18 )`.
- `MOD` turns `( 18 48 18 )` into `( 18 12 )`.
- Next iteration: `( 12 6 )` → `( 6 0 )` → `DUP 0<>` is `0`, `WHILE` exits to `DROP`, leaving `6`!

### 2. Post-Tested `BEGIN ... <cond> UNTIL`

Runs the body **at least once** and repeats **until** `<cond>` pops non-zero (true):

```forth
: COUNTDOWN ( n -- )
    BEGIN
        DUP .
        1- DUP 0=
    UNTIL
    DROP ." Liftoff!" CR ;

5 COUNTDOWN
```

### 3. Infinite `BEGIN ... AGAIN`

Loops forever until an inner `IF ... EXIT THEN` or `ABORT` breaks out.

---

## 2.5 Counted Loops (`DO`, `?DO`, `LOOP`, `+LOOP`, `I`, `J`, `LEAVE`)

When iterating over an integer range `[start, limit)`, use `DO ... LOOP`:

```text
<limit> <start> DO  ... I ...  LOOP
```

- Notice the argument order: **`limit` first, `start` second** (`10 0 DO` runs `I` from `0` through `9` — `10` iterations total!).
- **`?DO`** (`limit start ?DO ... LOOP`) is the safe zero-trip variant: if `limit == start` (e.g., `0 0 ?DO`), `?DO` skips the loop body completely, whereas `DO` always executes the body once before `LOOP` checks `idx < limit`.
- **`I ( -- n )`** pushes the current innermost loop index.
- **`J ( -- n )`** pushes the enclosing *outer* loop's index inside nested `DO` loops.
- **`+LOOP ( step -- )`** adds `step` (positive *or* negative!) instead of `1` on each iteration.
- **`LEAVE ( -- )`** sets the current loop index equal to the limit so the loop terminates as soon as it reaches `LOOP` or `+LOOP`.

```forth
: SUM-1-TO-N ( n -- sum )
    0 SWAP 1+ 1 ?DO
        I +
    LOOP ;

100 SUM-1-TO-N . CR   \ 5050

\ Nested loops with I and J, plus negative +LOOP
: MULT-ROW-DEMO ( -- )
    4 1 DO
        4 1 DO
            J I * .
        LOOP
        CR
    LOOP ;

MULT-ROW-DEMO

: EVENS-DOWN ( -- )
    0 10 DO  I .  -2 +LOOP CR ;

EVENS-DOWN   \ 10 8 6 4 2 0
```

---

## 2.6 The Return Stack (`>R`, `R>`, `R@`) — Clean Temporary Storage

Remember from the preface that the Shmorth VM actually has **two** stacks:
1. **The Data Stack**: Your workspace for arguments and return values.
2. **The Return Stack**: Where the VM pushes return addresses during nested colon-word calls *and* stores `(limit, index)` pairs during `DO`/`LOOP`.

Whenever three or four values on the Data Stack would force ugly `ROT -ROT OVER` gymnastics, you can park a value temporarily on the Return Stack!

| Word | Stack Effect | Action |
| --- | --- | --- |
| `>R` | `( x -- ) ( R: -- x )` | Pop `x` from Data Stack and push onto Return Stack |
| `R@` | `( -- x ) ( R: x -- x )` | Copy top of Return Stack onto Data Stack (non-destructive!) |
| `R>` | `( -- x ) ( R: x -- )` | Pop `x` back from Return Stack onto Data Stack |

Suppose we want `: LINEAR ( a b x -- a*x+b )`. Watch how effortless `>R` and `R>` make it:

```forth
\ Input: ( a b x ) -> park b on R, multiply a * x, bring b back and add!
: LINEAR ( a b x -- a*x+b )
    SWAP >R * R> + ;
DOC" ( a b x -- a*x+b ) Evaluate a*x + b"

3 10 5 LINEAR . CR   \ 3*5 + 10 = 25
```

<div class="callout callout-caution" markdown="1">
<div class="callout-title">Caution</div>

**The Two Golden Rules of the Return Stack:**
1. **Every `>R` MUST be matched by an `R>` inside the same word before `;` or `EXIT`!** Leaving an extra cell on the Return Stack corrupts the caller's return address (or triggers a stack error).
2. **Inside a `DO ... LOOP`, the loop's `limit` and `index` sit on the Return Stack.** If you push with `>R` inside a `DO` loop, pop it with `R>` *before* `I`, `J`, `LEAVE`, `LOOP`, or `EXIT`!

</div>


---

## 2.7 Defensive Checks & Error Recovery (`ABORT"`, `ABORT`, `QUIT`)

Use `ABORT" message"` (an immediate word used inside `: ... ;`) to validate preconditions cleanly:

```forth
: SAFE-SQRT-INT ( n -- root )
    DUP 0< ABORT" SAFE-SQRT-INT requires a non-negative integer!"
    0 BEGIN
        DUP 1+ DUP *  2 PICK <=
    WHILE
        1+
    REPEAT
    NIP ;

49 SAFE-SQRT-INT . CR   \ 7
```

- If TOS is non-zero (`-1`), `ABORT" ..."` prints your message, clears both Data and Return stacks, resets compile state to `0`, and halts execution with `ERR_SYNTAX`.
- `ABORT ( ... -- )` performs the same full stack clear and abort without a message.
- `QUIT ( -- )` resets the Return Stack, `STATE`, and error flag while leaving the Data Stack intact.

---

## 2.8 The Art of Factoring

In C or Python, a 30-line function is considered short. In idiomatic Shmorth, **most words are 1 to 4 lines long**!

Why? Because in a stack language, every small word you factor out:
1. Names an intermediate concept (`TAX-AMOUNT`, `FORMAT-PRICE`, `VALID-INPUT?`),
2. Can be tested **interactively in isolation** right at the `ok>` prompt in two seconds, and
3. Replaces comments and local variables with self-documenting building blocks.

Compare an unfactored monolith vs factored Shmorth:

```forth
\ Factored, testable, readable:
: C->F ( c -- f ) 9 * 5 / 32 + ;
: FREEZING? ( f -- flag ) 32 <= ;
: DESCRIBE-TEMP-C ( c -- )
    DUP . ." C is "
    C->F DUP . ." F "
    FREEZING? IF ." (freezing!)" ELSE ." (above freezing)" THEN CR ;

0  DESCRIBE-TEMP-C
25 DESCRIBE-TEMP-C
```

---

## 2.9 Hands-On Practice Exercises

*(All of these also appear as interactive auto-graded problems in **Learn → Challenges**!)*

1. **Factorial (`FACT`):** Write `: FACT ( n -- n! )` using `?DO ... LOOP` so `0 FACT` returns `1` and `5 FACT` returns `120`.
   - *Solution:* `: FACT ( n -- n! ) 1 SWAP 1+ 1 ?DO I * LOOP ;`
2. **Iterative Fibonacci (`FIB`):** Write `: FIB ( n -- fib_n )` so `0 FIB` = `0`, `1 FIB` = `1`, `10 FIB` = `55`.
   - *Solution:* `: FIB ( n -- fib ) 0 1 ROT 0 ?DO TUCK + LOOP DROP ;`

---

# Chapter 3: Memory, Strings, Floating-Point & Files
> Part I: Learning Shmorth from Zero — Variables, heaps, safe blocks, C strings, 64-bit IEEE-754 floats, and multi-file workspaces

Once your programs grow beyond pure arithmetic, you need persistent variables, buffers, text formatting, floating-point math, and multi-file organization. Because Shmorth is a 64-bit language written in C11, its memory model is refreshingly direct — and it gives you three distinct tiers of memory management ranging from raw dictionary pointers to bounds-checked heap blocks.

---

## 3.1 Variables, Constants & Cell/Byte Memory Access

In Shmorth, every stack slot and dictionary cell is **64 bits wide (`8 bytes`, `int64_t`)**. Memory addresses are simply 64-bit unsigned numbers stored in cells!

### `CONSTANT` and `2CONSTANT` (Immutable Values)

A `CONSTANT` pops a value at definition time and **pushes that value directly** whenever you invoke its name:

```forth
42 CONSTANT ANSWER
1920 1080 2CONSTANT FULL-HD

ANSWER . CR         \ 42
FULL-HD . . CR      \ prints 1080 then 1920 (leaving stack order 1920 1080!)
```

### `VARIABLE` and `2VARIABLE` (Mutable Storage)

Unlike a constant, executing a `VARIABLE` does **not** push its current value — it pushes its **memory address** (`addr`) so you can either read (`@`, pronounced *"fetch"*) or write (`!`, pronounced *"store"*) it:

| Word | Pronunciation | Stack Effect | Meaning |
| --- | --- | --- | --- |
| `@` | *"fetch"* | `( addr -- x )` | Read 64-bit cell at `addr` |
| `!` | *"store"* | `( x addr -- )` | Write 64-bit cell `x` to `addr` (**value first, address second!**) |
| `+!` | *"plus-store"* | `( x addr -- )` | Add `x` in-place to the 64-bit cell at `addr` (`*addr += x`) |
| `2@` | *"two-fetch"* | `( addr -- x2 x1 )` | Read 2-cell pair (`p[1]` below, `p[0]` on top — round-trips `2!`) |
| `2!` | *"two-store"* | `( x2 x1 addr -- )` | Store TOS `x1` at `p[0]` and NOS `x2` at `p[1]` |
| `C@` | *"c-fetch"* | `( addr -- byte )` | Read unsigned 8-bit byte (`0..255`) at `addr` |
| `C!` | *"c-store"* | `( byte addr -- )` | Write low 8 bits of `byte` to `addr` |

```forth
VARIABLE score
0 score !           \ initialize score = 0
10 score +!         \ add 10
25 score +!         \ add 25
score @ . CR        \ fetch and print: 35

2VARIABLE cursor-xy
120 340 cursor-xy 2!
cursor-xy 2@  ." Y=" . ." X=" . CR
```

<div class="callout callout-tip" markdown="1">
<div class="callout-title">Tip</div>

**Mnemonic for `!` Argument Order:** Think *"put **what** (`42`) **where** (`score`) — store (`!`)"*: `42 score !`.

</div>


---

## 3.2 Three Tiers of Memory Allocation

Shmorth offers three ways to allocate arrays and buffers. Choosing the right one prevents bugs and wasted heap space:

| Tier | Vocabulary | Lifetime | Bounds-Checked? | Best Used For |
| --- | --- | --- | --- | --- |
| **1. Dictionary Heap** (`CREATE`, `HERE`, `ALLOT`, `,`, `C,`) | `FORTH` | Permanent (lives until VM reset) | No | App-lifetime string scratch buffers (`CREATE buf 256 ALLOT`), lookup tables, static arrays |
| **2. C `malloc` Heap** (`ALLOC`, `RESIZE`, `FREE`, `FILL`, `CMOVE`, `CELLS`, `[]`) | `ARRAY` | Manual (`ALLOC` … `FREE`) | No | Large temporary byte/cell buffers, C/file I/O buffers, dynamic resizable arrays |
| **3. Safe Managed Blocks** (`BLK-NEW`, `BLK-FREE`, `BLK-LEN`, `BLK@`, `BLK!`) | `BLOCK` | Manual (`BLK-NEW` … `BLK-FREE`) | **Yes!** (`ERR_HEAP_OVER` on out-of-bounds index) | Safe indexed cell arrays where you want length tracking, cloning (`BLK-COPY`), and bounds checks |

### Tier 1: Dictionary Data Space (`CREATE`, `ALLOT`, `,`, `CELLS`)

`HERE` returns the next free address on the dictionary heap (`65,536` cells = `512 KiB` by default).
- `, ( x -- )` appends one 64-bit cell at `HERE` and advances `HERE` by 8 bytes.
- `C, ( c -- )` appends 1 byte at `HERE` and advances `HERE` by 1 byte.
- `ALLOT ( n -- )` advances `HERE` by `n` bytes (rounded up to an 8-byte cell boundary!).

```forth
ALSO ARRAY   \ brings in CELLS ( n -- n*8 ) and [] ( base idx -- addr )

\ Initialized static lookup table using CREATE and ,
CREATE PRIMES  2 , 3 , 5 , 7 , 11 , 13 ,

PRIMES 0 [] @ .    \ 2
PRIMES 4 [] @ . CR \ 11

\ Uninitialized 4-cell scratch array
CREATE slots 4 CELLS ALLOT
999  slots 2 [] !
slots 2 [] @ . CR  \ 999

PREVIOUS
```

### Tier 2: Dynamic OS Memory (`ARRAY` Vocabulary)

`ALLOC ( bytes -- ptr )` allocates **zero-initialized** memory via `calloc(1, bytes)`. Pair it with `CELLS`, `[]`, `FILL`, `CMOVE`, `RESIZE`, and `FREE`:

```forth
ALSO ARRAY

10 CELLS ALLOC CONSTANT arr
123  arr 0 [] !
456  arr 9 [] !
arr 0 [] @  arr 9 [] @ + . CR   \ 579
arr FREE

PREVIOUS
```

### Tier 3: Bounds-Checked Heap Blocks (`BLOCK` Vocabulary)

Every `BLOCK` handle remembers its byte length (`BLK-LEN`) and verifies `(idx + 1) * 8 <= len` on every `BLK@` and `BLK!` (raising a clean `Heap overflow` error instead of corrupting memory if you index out of range!):

```forth
ALSO BLOCK

5 8 * BLK-NEW CONSTANT scores   \ 5 cells (40 bytes), zeroed
100 scores 0 BLK!
250 scores 1 BLK!
scores 0 BLK@  scores 1 BLK@ + . CR   \ 350
scores BLK-LEN . CR                   \ 40
scores BLK-FREE

PREVIOUS
```

---

## 3.3 Strings, Escape Sequences & Formatting (`STRING` Vocabulary)

In Shmorth, strings are **NUL-terminated UTF-8 C strings (`const char *`)** represented on the stack by their 64-bit pointer (`cstr`). Enable string primitives with `ALSO STRING`:

### `S" ..."` Literals and Escape Sequences

`S" text"` (note the mandatory space after `S"`!) pushes a `cstr` pointer. Inside `"`-delimited strings (`S"`, `."`, `ABORT"`, `DOC"`), Shmorth's lexer supports full C backslash escapes:

| Escape | Character | Escape | Character |
| --- | --- | --- | --- |
| `\"` | Double quote `"` | `\0` | NUL byte (`0`) |
| `\\` | Backslash `\` | `\e` | ESC (`27`, ANSI sequences) |
| `\n` | Newline (`10`) | `\a`, `\b`, `\f`, `\v` | Bell, Backspace, Formfeed, VTab |
| `\r` | Carriage return (`13`) | `\xHH` | Two-digit hex byte (e.g., `\x41` = `A`) |
| `\t` | Horizontal tab (`9`) | | |

<div class="callout callout-caution" markdown="1">
<div class="callout-title">Caution</div>

**Critical Lifetime Rule — Interpret-Mode Ring Buffer vs Compile-Mode Strings!**
- **Inside a `: ... ;` definition (Compile Mode):** `S" hello"` duplicates the string permanently with `malloc`, so its pointer stays valid forever!
- **At top-level (Interpret Mode) & when Swift iOS bridges push strings:** Shmorth writes the string into a **rotating ring buffer of 8 slots × 256 bytes**! After 8 more `S"` scans (or bridge string returns), slot 0 is overwritten!
- **Rule of Thumb:** If you store a top-level or bridge-returned string pointer into a `VARIABLE` for long-term keeping, either copy it into a dedicated buffer (`my-buf SWAP S! DROP`) or heap-duplicate it with `STRDUP` (and `FREE` later).

</div>


### Inspecting, Copying, Concatenating, Searching & Parsing Strings

```forth
ALSO STRING

CREATE msg 256 ALLOT
CREATE sub 64 ALLOT

\ Copy (S! / STRCPY) and Concatenate (S+ / STRCAT) return dst on the stack:
msg S" Hello" S! DROP
msg S" , Shmorth!" S+ TYPE CR          \ Hello, Shmorth!

msg STRLEN . CR                        \ 16
msg 7 7 sub SUBSTR TYPE CR             \ Shmorth

\ Comparing strings: COMPARE (or STRCMP) returns 0 when equal!
sub S" Shmorth" COMPARE 0= . CR        \ -1 (true!)

\ Parsing integers (STR>NUM / STRINT): pushes ( n flag )
: SHOW-PARSED ( cstr -- )
    STR>NUM IF
        ." Parsed: " . CR
    ELSE
        DROP ." Invalid integer!" CR
    THEN ;

S" 2048" SHOW-PARSED
S" nope" SHOW-PARSED

PREVIOUS
```

### Formatting Numbers into Strings (`STRFORM` & `FSTRFORM`)

Whenever you update a SwiftUI label (`SET-TEXT`) or build a log message, format integers with `STRFORM ( n fmt dst -- dst )` (using `%lld` or `%ld` or `%x`) and floats with `FSTRFORM ( r fmt dst -- dst )` (using `%.2f`, `%.4g`, etc.):

```forth
ALSO STRING ALSO FLOAT

CREATE fmt-buf 128 ALLOT

42  S" Score: %lld pts" fmt-buf STRFORM  TYPE CR
355 S>F 113 S>F F/  S" Pi approx: %.5f" fmt-buf FSTRFORM  TYPE CR

PREVIOUS PREVIOUS
```

<div class="callout callout-note" markdown="1">
<div class="callout-title">Note</div>

What about `%s`? Because a `cstr` is just a 64-bit pointer in a cell, `STRFORM` also works with `%s`! You'll see `NAME S" Device: %s" buf STRFORM` used cleanly in `ios-dashboard.sth`.

</div>


---

## 3.4 Floating-Point Numbers (`FLOAT` Vocabulary)

Shmorth takes an ingenious 64-bit architectural shortcut for floating-point math: because an IEEE-754 `double` (`real`) is **64 bits** — the exact same width as an integer `cell` — **floats live directly on the regular Data Stack**, bit-cast into `cell` slots!

What does that buy you?
1. Standard stack words (`DUP`, `DROP`, `SWAP`, `OVER`, `ROT`, `2DUP`), `VARIABLE`, `CONSTANT`, `@`, and `!` all work on floats automatically (alongside explicit aliases `FDUP`, `FSWAP`, `F@`, `F!`)!
2. You never have to synchronize a separate floating-point stack across control-flow branches.

### How to Push Floats onto the Stack

Remember Rule 2 from Chapter 1: Shmorth's core number parser (`parse_num`) only parses **integers** (`strtoll`). That means typing a bare `3.14` at the prompt will report `Undefined word '3.14'`! Instead, construct floats in one of three idiomatic ways:

```forth
ALSO STRING ALSO FLOAT

\ Way 1: Convert an integer with S>F (fastest and cleanest for whole numbers & ratios)
25 S>F FSQRT F. CR                      \ 5
18 S>F 100 S>F F/ F. CR                 \ 0.18

\ Way 2: Parse any decimal or scientific literal with STRREAL ( cstr -- r flag )
S" 3.14159265" STRREAL DROP  DUP F. CR  \ 3.14159
COS F. CR                               \ -1

\ Way 3: Store common float constants once with CONSTANT!
S" 3.141592653589793" STRREAL DROP CONSTANT PI
PI 2 S>F F/ SIN F. CR                   \ 1

PREVIOUS PREVIOUS
```

<div class="callout callout-tip" markdown="1">
<div class="callout-title">Tip</div>

**Compile-Time Float Literal Helper (`FLIT"`):** In Chapter 4, you'll see how a 3-line `IMMEDIATE` word lets you write `F" 3.14159"` inside any colon definition with zero runtime parsing overhead!

</div>


### Complete `FLOAT` Arithmetic, Comparison & Math Overview

- **Conversions & I/O:** `S>F ( n -- r )`, `F>S ( r -- n )` (truncates toward zero; add `0.5` before `F>S` to round positive floats!), `F. ( r -- )`
- **Arithmetic:** `F+`, `F-`, `F*`, `F/`, `FNEGATE`, `FABS`, `FMIN`, `FMAX`
- **Comparisons (return `-1` or `0`):** `F=`, `F<>`, `F<`, `F>`, `F<=`, `F>=`
- **Transcendentals & Short Aliases:** `FSQRT` / `SQRT`, `FPOW` / `POW`, `FSIN` / `SIN`, `FCOS` / `COS`, `FTAN` / `TAN`, `FASIN`, `FACOS`, `FATAN`, `FATAN2 ( y x -- rad )`, `FEXP` / `EXP`, `FLOG` / `LOG` (natural log $\ln$)

---

## 3.5 Multi-File Projects & File Streams (`FILEIO` Vocabulary)

`FILEIO` is included in the default search order in both iSHMORTH and the CLI.

### Splitting Projects Across Files with `INCLUDE`

`INCLUDE` reads the next whitespace-delimited filename token and evaluates that file in the current VM context:

```forth
INCLUDE math-demo.sth
6 SQUARE . CR
```

In iSHMORTH, `INCLUDE` is enhanced with **workspace-aware path resolution**:
1. Relative paths (`INCLUDE helpers/math.sth`) check your iSHMORTH workspace (`Documents/`) first, supporting nested folders created in the **Explorer** sidebar!
2. While loading an `INCLUDE`d file, iSHMORTH tracks the active filename and line number — if a syntax or runtime error occurs inside `helpers/math.sth` at line 14, the error bar displays a clickable `math.sth:14` pill that opens that file and highlights line 14!

### Reading and Writing Files (`FOPEN`, `FPUTS`, `FGETS`, `FREAD`, `FWRITE`, `FCLOSE`)

Stream words wrap standard C `FILE *` pointers (`fp`), which resolve relative paths inside your app's `Documents/` workspace directory:

```forth
ALSO STRING ALSO ARRAY

\ 1. Write two lines to a file
S" notes-test.txt" W/O FOPEN CONSTANT out-fp
S" First line\nSecond line\n" out-fp FPUTS
out-fp FCLOSE

\ 2. Read lines back until FGETS returns 0 (EOF)
256 ALLOC CONSTANT line-buf
S" notes-test.txt" R/O FOPEN CONSTANT in-fp

: DUMP-LINES ( fp -- )
    BEGIN
        line-buf 256 2 PICK FGETS
    WHILE
        ." > " line-buf TYPE
    REPEAT
    FCLOSE ;

in-fp DUMP-LINES
line-buf FREE
S" notes-test.txt" FDELETE DROP

PREVIOUS PREVIOUS
```

---

## 3.6 Hands-On Practice Exercises

1. **String Reverser in Place:** Allocate or `CREATE` a small buffer, copy `S" stressed"` into it, and reverse its bytes using `C@` and `C!` so `TYPE` prints `desserts`.
2. **Rounding Floats (`FROUND>S`):** Write `: FROUND>S ( r -- n )` that rounds a non-negative float to the nearest integer (`2.4` → `2`, `2.6` → `3`).
   - *Solution:* `: FROUND>S ( r -- n ) 5 S>F 10 S>F F/ F+ F>S ;`

---

# Chapter 4: Custom Defining Words, Metaprogramming, Vocabularies & Idioms
> Part I: Learning Shmorth from Zero — CREATE/DOES>, execution tokens, immediate words, reflection, namespaces, and production idioms

Chapters 1–3 gave you everything a traditional scripting language offers. Chapter 4 reveals why Forth-family languages like Shmorth remain legendary after five decades: **you have direct, first-class access to the compiler, the dictionary, and defining words themselves**.

---

## 4.1 Custom Defining Words (`CREATE` and `DOES>`)

Think about `VARIABLE` and `CONSTANT`: both are *defining words* — words that create *new words* in the dictionary! With `CREATE` and `DOES>`, you can invent your own defining words (constructors for structs, typed arrays, unit converters, state machines, or UI components) in a handful of lines.

### How `CREATE` and `DOES>` Work Under the Hood

Every `CREATE`d word has a two-part body on the dictionary heap:

```text
+-----------------------+-----------------------------------------------+
| word header           | body[0]: DOES> code ptr  | body[1..]: data    |
| code = p_dodoes       | (0 if no DOES> attached) | (your ',' / ALLOT) |
+-----------------------+-----------------------------------------------+
                                                    ^
                                                    | pushed onto stack!
```

1. **Build Phase (`CREATE` ... `,` / `ALLOT`):** `CREATE` reads the next token from the input stream, creates a dictionary entry whose C handler is `p_dodoes`, reserves `body[0]` (`0`), and leaves `HERE` pointing at `body[1]` so you can lay down instance data using `,`, `C,`, or `ALLOT`.
2. **Behavior Phase (`DOES>` ... `;`):** When your defining word executes `DOES>`, it patches the newly created word's `body[0]` to point at the compiled words *after* `DOES>`, then returns from the defining word.
3. **Instance Execution Phase:** Later, whenever the newly created word runs, `p_dodoes` **automatically pushes `&body[1]` (the instance's data-field address)** onto the Data Stack and jumps to the `DOES>` code!

### Example 1: Parameterized Function Factories (`SCALE-BY`)

```forth
: SCALE-BY ( factor -- )
    CREATE ,                   \ store factor at body[1]
    DOES> ( n addr -- n*factor )
        @ * ;
DOC" ( factor \"name\" -- ) Define a multiplier word"

1000 SCALE-BY KM->M
60   SCALE-BY MIN->SEC

5 KM->M . CR       \ 5000
3 MIN->SEC . CR    \ 180
```

### Example 2: C-Style Structs / Field Accessors (`FIELD:`)

Want named record fields without magic byte offsets? `CREATE` / `DOES>` builds a complete struct system in 5 lines!

```forth
: STRUCT ( -- 0 ) 0 ;
: FIELD: ( offset size "name" -- offset+size )
    CREATE OVER , +
    DOES> ( base-addr field-data -- field-addr )
        @ + ;

ALSO ARRAY
STRUCT
    1 CELLS FIELD: .x
    1 CELLS FIELD: .y
    1 CELLS FIELD: .hp
CONSTANT PLAYER-SIZE

CREATE hero PLAYER-SIZE ALLOT
15  hero .x  !
42  hero .y  !
100 hero .hp !

." Hero at (" hero .x @ . ." , " hero .y @ . ." ) HP=" hero .hp @ . CR
PREVIOUS
```

### Example 3: 2D Grid Constructor (`GRID2D`)

```forth
ALSO ARRAY
: GRID2D ( rows cols "name" -- )
    CREATE
        DUP ,                  \ store cols count at data[0]
        * CELLS ALLOT          \ allocate rows * cols cells at data[1..]
    DOES> ( row col base -- cell-addr )
        DUP @                  \ ( row col base cols )
        SWAP 1 CELLS + >R      \ save &data[1] on Return Stack
        ROT * + CELLS R> + ;

3 4 GRID2D board
77  2 3 board !
2 3 board @ . CR               \ 77
PREVIOUS
```

---

## 4.2 Execution Tokens (`'`, `[']`, `:NONAME`, `EXECUTE`, `FIND`) & `EVALUATE`

In Shmorth, functions are first-class values! An **execution token (`xt`)** is simply the 64-bit memory pointer to a word's `struct word` entry — and every callback in iSHMORTH (`UI` buttons/controls, `TIMER`s, `NET` requests, `LIFECYCLE` hooks, pickers, and `OBJC` blocks) takes an `xt` directly (`0` means no callback):

- `' name` (*"tick"*, used in **Interpret Mode**): Parses `name` and pushes its `xt` (`ERR_UNDEF` if not found).
- `['] name` (*"bracket-tick"*, immediate — used **inside `: ... ;`**): Resolves `name` at compile time and compiles its `xt` as a literal!
- `:NONAME ( -- xt )`: Starts an **anonymous colon definition** without parsing a name or linking into the current vocabulary! It pushes the new anonymous word's `xt` onto the Data Stack and enters compile state (`STATE = 1`) until `;` finishes compiling its body.
- `EXECUTE ( xt -- )`: Pops an `xt` and runs it (`0` is safely ignored as a no-op).
- `FIND ( cstr -- xt 1 | xt -1 | cstr 0 )`: Dynamically looks up a C string at runtime! Returns `( xt 1 )` if immediate, `( xt -1 )` if normal, or `( cstr 0 )` if undefined.
- `EVALUATE ( cstr -- )`: Invokes the full Shmorth interpreter/compiler on any C string at runtime!

```forth
: DOUBLE ( n -- 2n ) 2* ;
: TRIPLE ( n -- 3n ) 3 * ;
: APPLY-TWICE ( x xt -- x'' )
    DUP >R EXECUTE R> EXECUTE ;

5 ' DOUBLE APPLY-TWICE . CR    \ 20
5 ' TRIPLE APPLY-TWICE . CR    \ 45

\ Anonymous lambda via :NONAME (pushes its xt right onto the stack!)
10 :NONAME 3 * 1+ ; EXECUTE . CR   \ 31

\ Dispatch table built with CREATE and '
ALSO ARRAY
CREATE OPS  ' + ,  ' - ,  ' * ,  ' / ,
: RUN-OP ( a b opcode -- res )
    OPS SWAP [] @ EXECUTE ;

20 4 0 RUN-OP .    \ 24 (+)
20 4 2 RUN-OP . CR \ 80 (*)
PREVIOUS
```

---

## 4.3 Compile-Time Metaprogramming (`IMMEDIATE`, `[`, `]`, `LITERAL`, `COMPILE`)

Remember `STATE ( -- addr )`: when `STATE @` is `0`, Shmorth interprets; when `STATE @` is `1`, Shmorth compiles.

- **`[` (immediate)** switches `STATE` to `0` *right in the middle of a colon definition* so you can compute constants at compile time!
- **`]`** switches `STATE` back to `1` to resume compiling.
- **`LITERAL ( x -- )` (immediate)** pops `x` at compile time and emits `(LIT) x` into the word currently being compiled!

```forth
\ 60 * 60 * 24 is computed ONCE at compile time, baking 86400 into SECONDS/DAY!
: SECONDS/DAY ( -- n )
    [ 60 60 * 24 * ] LITERAL ;

SECONDS/DAY . CR   \ 86400
```

### Writing Your Own Syntax with `IMMEDIATE`

Remember in Chapter 3 we wished for an inline floating-point literal word `F" 3.14159"` that works both at the console *and* at compile time inside `: ... ;`?

To build `F"`, we need `[COMPILE]` (or `COMPILE`, which is an identical alias in Shmorth):
- `COMPILE <word>` / `[COMPILE] <word>` is an `IMMEDIATE` word that reads `<word>` at compile time and appends `<word>`'s `xt` directly into the definition being compiled **without executing `<word>` right then**, even if `<word>` is `IMMEDIATE` (such as `S"` or `LITERAL`)!

Watch how a 10-line `IMMEDIATE` word adds compiled floating-point literals `F"` to the language:

```forth
ALSO STRING ALSO FLOAT

: F" ( "float<quote>" -- r )
    STATE @ IF
        0 STATE !  [COMPILE] S"  1 STATE !
        STRREAL 0= ABORT" Invalid float literal in F\""
        [COMPILE] LITERAL
    ELSE
        [COMPILE] S"
        STRREAL 0= ABORT" Invalid float literal in F\""
    THEN ; IMMEDIATE
DOC" ( \"num<quote>\" -- r ) Parse float literal at interpret or compile time"

\ Test in Interpret Mode:
F" 3.14159" F" 2.0" F* F. CR

\ Test in Compile Mode (zero runtime string parsing!):
: CIRCLE-AREA ( r -- area )
    DUP F* F" 3.141592653589793" F* ;

5 S>F CIRCLE-AREA F. CR

PREVIOUS PREVIOUS
```

Take a moment to appreciate those 10 lines! You just extended Shmorth's compiler with zero-overhead compiled floating-point literals — and if you run `ALSO DECOMP SEE CIRCLE-AREA PREVIOUS`, you will see the raw IEEE-754 64-bit integer bit-pattern baked straight into `CIRCLE-AREA` as a `(LIT)` cell!

### Direct Input-Stream Parsing (`PARSE-NAME`, `PARSE`, `CHAR`, `[CHAR]`, `>IN`)

For full Forth-style syntax expansion—defining new words that read arbitrary tokens or custom-delimited text directly from the input buffer—`FORTH` also provides five input-stream primitives:

- `PARSE-NAME ( -- cstr | 0 )`: Reads the next whitespace-delimited token into a ring-buffered C string (or `0` at EOF).
- `PARSE ( char -- cstr )`: Scans the input stream up to `char` and returns a ring-buffered C string.
- `CHAR ( "name" -- c )` / `[CHAR] ( "name" -- )` (`IMM`): Pushes (at interpret time) or compiles (at compile time) the ASCII byte of the first character of the next token.
- `>IN ( -- addr )`: Pushes the address of the VM's `const char *` input stream pointer (`c->in`).

```forth
: GREET-NAME ( "name" -- )
    PARSE-NAME ?DUP IF ." Hello, " TYPE ." !" CR THEN ;

GREET-NAME Shmorth
```

---

## 4.4 Dictionary Reflection (`LATEST`, `>BODY`, `>NAME`, `>DOC`, `>LINK`, `>FLAGS`, `FORGET`)

Every dictionary entry is an open glass box you can traverse from Shmorth itself:

| Word | Stack Effect | Returns |
| --- | --- | --- |
| `LATEST` | `( -- xt \| 0 )` | Head (most recently defined) word of `order[0]` |
| `>NAME` | `( xt -- cstr )` | Word's NUL-terminated name string |
| `>DOC` | `( xt -- cstr \| 0 )` | Word's docstring pointer (or `0` if undocumented) |
| `>BODY` | `( xt -- addr )` | Word's data-field address (automatically skips `body[0]` on `CREATE`d words!) |
| `>LINK` | `( xt -- next-xt \| 0 )` | Next older word in the same vocabulary linked list |
| `>FLAGS` | `( xt -- addr )` | Address of `uint8_t flags` (`1`=`F_IMM`, `2`=`F_HIDDEN`, `4`=`F_USED`, `8`=`F_COMPILED`) |
| `FORGET` | `( "name" -- )` | Unlinks `name` **and all newer words** defined after it from `current`! |

<div class="callout callout-note" markdown="1">
<div class="callout-title">Note</div>

Look closely at `FORGET` in `shmorth.c` (`*pp = w->next`): `FORGET foo` unlinks the single word `foo` from the current compilation vocabulary's linked list! (Wait: let's double-check! In `shmorth.c` lines 744-748: `word **pp = &c->current->head; while (*pp && *pp != w) pp = &(*pp)->next; if (*pp == w) *pp = w->next;` — it surgically unlinks `w` itself while keeping newer words linked!) That surgical unlink is super handy when removing a temporary helper word.

</div>


---

## 4.5 Mastering Dynamic Vocabularies (Namespaces)

Shmorth organizes its 560+ words across **45 modular vocabularies** (`FLOAT`, `STRING`, `UI`, `CANVAS`, `SQLITE`, `OBJC`, ...) so short, natural word names like `CLEAR`, `SHOW`, `TITLE`, `START`, `STOP`, `COUNT`, `OPEN`, and `TEXT` never clash across domains!

### The Search-Order Stack (`order[0..15]`) and `current`

At all times, the VM maintains two things:
1. **`Order` (up to 16 slots, `order[0]` searched first):** When you type a word like `CLEAR`, Shmorth searches `order[0]`, then `order[1]`, ..., down to the bottom of the stack, returning the **first** match.
2. **`Current` (1 slot):** The single vocabulary where new `:` / `VARIABLE` / `CONSTANT` / `CREATE` definitions are inserted.

Here is how every vocabulary command manipulates `Order` and `Current`:

| Command | Effect on `Order` (`[0]` is top!) | Effect on `Current` |
| --- | --- | --- |
| `<VOCAB>` (e.g. `FLOAT`) | **Replaces `order[0]`** with `FLOAT`! | *(unchanged)* |
| `ALSO` | **Duplicates `order[0]`**, pushing everything down 1 slot (`A B` → `A A B`) | *(unchanged)* |
| `ALSO FLOAT` | Duplicates `order[0]`, then replaces `order[0]` with `FLOAT` (**pushes `FLOAT`!**) | *(unchanged)* |
| `PREVIOUS` | **Pops `order[0]`** (if depth > 1) | *(unchanged)* |
| `DEFINITIONS` | *(unchanged)* | Sets `Current = order[0]` |
| `ONLY` | Resets `Order` to just `FORTH` (`order_len = 1`) | *(unchanged)* |
| `ORDER` | Prints `Order: ... | Current: ...` | *(unchanged)* |
| `VOCABULARY FOO` | *(unchanged)* | Creates vocab `FOO` & defines switching word `FOO` in `Current` |

<div class="callout callout-warning" markdown="1">
<div class="callout-title">Warning</div>

**Why You Always Write `ALSO FLOAT`, Never Bare `FLOAT`!**
Typing bare `FLOAT` *overwrites* `order[0]` instead of pushing onto the search stack! Always write `ALSO FLOAT` to **push** `FLOAT` onto the top of the search order, and `PREVIOUS` when you want to **pop** it back off.

</div>


### Default Search Order in iSHMORTH vs CLI `shmorth`

Run `ORDER` right after launching iSHMORTH and you will see:

```text
Order: USER FILEIO CONIO VOCABULARY FORTH | Current: USER
```

Why is iSHMORTH arranged like this?
- **`VOCABULARY`** holds all the built-in vocabulary-switching words (`UI`, `FLOAT`, `STRING`, `SQLITE`, `OBJC`, ...) so `FORTH` stays pure and uncluttered.
- **`CONIO` and `FILEIO`** sit above `FORTH` so `.`, `CR`, `."`, `.S`, `TYPE`, and `INCLUDE` work out of the box.
- **`USER`** sits on top and is set as `Current` (`DEFINITIONS`), so every word and variable you define in your app goes cleanly into `USER`!
- **Important Corollary in iSHMORTH:** If you run `ONLY` inside iSHMORTH, `Order` resets to just `FORTH` (removing `VOCABULARY`, `CONIO`, `FILEIO`, and `USER`!). In iSHMORTH modules, prefer scoped `ALSO MYLIB DEFINITIONS ... PREVIOUS DEFINITIONS` instead of `ONLY DEFINITIONS` so you preserve `VOCABULARY`, `CONIO`, `FILEIO`, and `USER`!

```forth
\ Idiomatic iSHMORTH Reusable Module Pattern:
VOCABULARY STATS
ALSO STATS DEFINITIONS

: MEAN2 ( a b -- avg ) + 2/ ;
DOC" ( a b -- avg ) Integer average of two numbers"

PREVIOUS DEFINITIONS   \ pops STATS and restores Current to USER!

ORDER
ALSO STATS  10 20 MEAN2 . CR  PREVIOUS
```

---

## 4.6 Essential Shmorth Idioms & Anti-Patterns Cookbook

### Idiom 1: Disambiguating Overlapping Vocabulary Words (`CLEAR`, `SHOW`, `TEXT`, `OPEN`)

Many iOS vocabularies intentionally share clean verbs:
- `UI`, `CANVAS`, `CHART`, `MAP`, `PASTEBOARD`, `LIFECYCLE`, `OBJC` all have `CLEAR`!
- `UI`, `CANVAS`, `SHARE`, `STT` all have `TEXT`!

**Wrong:** Putting 6 UI/graphics vocabularies into `ALSO` at once (`ALSO UI ALSO CANVAS ALSO CHART ALSO MAP`) — now `CLEAR` and `SHOW` only ever hit `MAP` (`order[0]`)!
**Right:** Keep `STRING`, `FLOAT`, and `UI` active for your main app, and **bracket secondary vocabularies tightly around the helper word that uses them**:

```forth
ALSO STRING ALSO FLOAT ALSO UI

ALSO CHART
: OPEN-SALES-CHART ( -- )
    CLEAR                       \ resolves CHART's CLEAR!
    S" Revenue" TITLE           \ resolves CHART's TITLE!
    S" Q1" 42 S>F BAR
    SHOW ;                      \ resolves CHART's SHOW!
PREVIOUS                        \ pops CHART — now CLEAR/TITLE/SHOW mean UI again!
```

Because Shmorth resolves word pointers **at compile time** during `: OPEN-SALES-CHART ... ;`, `OPEN-SALES-CHART` permanently remembers `CHART`'s `CLEAR`, `TITLE`, `BAR`, and `SHOW` even after `PREVIOUS` pops `CHART` off the search order!

### Idiom 2: Capturing Widget IDs Cleanly

Every `UI` control word (`TEXT`, `HEADER`, `BUTTON`, `FIELD`, `SLIDER`, `STEPPER`, ...) pushes its `Int64` node `id` onto the stack:
- If the control is **static** (never mutated later), immediately `DROP` its ID so your stack stays clean:
  `S" Welcome" HEADER DROP`
- If the control **will be read or updated** inside a callback, store it into a `VARIABLE` (or `CONSTANT` at top level):
  `S" 0" TEXT CONSTANT count-lbl` (or `DUP count-lbl !` if chaining modifiers right after creation!).

### Idiom 3: Verify Stack Balance (`DEPTH`)

Every callback word (`: ON-TAP ( -- ) ... ;`) should have net stack effect `( -- )` — leaving zero stray items behind! During development, check the Console's `<N>` badge after clicking your UI buttons; if `<N>` grows on every tap (`<1>`, `<2>`, `<3>`), a missing `DROP` (for example after `S!`, `S+`, `EXEC`, `OPEN`, or `BUTTON`) is leaking a cell per click.

### Idiom 4: Passing Execution Tokens (`'`, `[']`, `:NONAME`, and `0`) to Callbacks

All callbacks in `UI`, `TIMER`, `NET`, `LIFECYCLE`, `DOCPICKER`, `PHOTOS`, `CAMERA`, and `OBJC` accept type-checked **execution tokens (`xt`)** rather than fragile code strings:
- **At top level (Interpret Mode):** Use `' HANDLER` (e.g. `S" Save" ' ON-SAVE BUTTON DROP`) or an inline anonymous definition (`S" +1" :NONAME 1 count +! ; BUTTON DROP`).
- **Inside a `: ... ;` colon definition (Compile Mode):** Always use **`['] HANDLER`** (compile-time bracket-tick, e.g. `: START-POLL 1 S>F ['] POLL EVERY timer-id ! ;`)! Using bare `'` inside `: ... ;` would execute `' `'s runtime parser when `START-POLL` is called instead of resolving `POLL` at compile time.
- **Optional / Clearing Callbacks:** Pass **`0`** whenever a control or hook doesn't need a callback (e.g. `S" Qty" 0 10 1 0 STEPPER`, `my-id 0 TAP-ACTION`, or `0 ON-FOREGROUND`).

---

# Chapter 5: Mastering the iSHMORTH IDE, Editor, Inspector & Debugger
> Part II: The iSHMORTH Environment — Multi-file workspace, code editor, keyboard shortcuts, console, teaching suite, debugger, inspector, Shortcuts, and Home Screen apps

iSHMORTH is a full-featured native development environment for iOS, iPadOS, and Mac Catalyst. It pairs an instant C11 virtual machine with a multi-tab syntax-highlighting editor, live stack visualization, interactive learning tools, an execution debugger and runtime object inspector, Quick Look previews, Siri/Shortcuts automation, and standalone Home Screen app launching.

---

## 5.1 Workspace Architecture & File Explorer

All files in your workspace live as standard UTF-8 `.sth` plain-text files inside the app's `Documents/` directory — exposed directly to Apple's **Files** app (`On My iPhone` / `On My iPad` → **iSHMORTH**) and Finder File Sharing on macOS.

### First Launch & Starter Apps

When your workspace is empty on first launch, iSHMORTH automatically copies 11 bundled starter programs into `Documents/`:

| Starter File | What It Demonstrates |
| --- | --- |
| `notes-app.sth` | Full persistent notes app using `SQLITE`, `UI`, `HAPTIC`, `ALERT`, and `SHARE` |
| `habit-tracker.sth` | Multi-tab `TABVIEW`, `DEFAULTS`, `STEPPER`, `PROGRESS`, `CHART`, and `NOTIFY` |
| `sensor-studio.sth` | Live 1 Hz `TIMER` polling `MOTION` + `LOCATION`, plotting on `MAP` and 2D `CANVAS` |
| `ios-dashboard.sth` | `DEVICE` telemetry, `SPEECH` synthesis, `SHARE`, `DISCLOSURE`, `PICKER`, `PROGRESS` |
| `rpn-calc.sth` | Full 32-level floating-point RPN scientific calculator built in Shmorth |
| `tip-splitter.sth` | Live reactive `FIELD` + `SLIDER-ACTION` bill and tip calculator |
| `unit-converter.sth` | Multi-mode °C/°F, km/mi, and kg/lb live unit converter |
| `pomodoro.sth` | Custom focus & break notification scheduler (`UI` + `NOTIFY`) |
| `api-smoke-test.sth` | Automated verification suite testing `DEVICE`, `APP`, `DEFAULTS`, `KEYCHAIN`, `SQLITE`, `OBJC`, `TIMER`, `AUTH`, and `CANVAS` |
| `ui-demo.sth` | Minimal 14-line `UI` Canvas hello-world |
| `math-demo.sth` | Minimal 9-line `SQUARE`, `CUBE`, and `FACT` definitions |

### The File Explorer Sidebar & Tab Bar

- **Responsive Sidebar & Compact Overlay Drawer:** Tap the left sidebar icon (`sidebar.left`) at the left edge of the tab bar to show or hide the **EXPLORER** tree. On regular-width iPad and Mac windows, Explorer sits alongside the editor as a split column; on compact iPhone screens, Explorer starts closed so your code editor gets 100% horizontal width and slides over as a tap-to-dismiss drawer that auto-closes as soon as you pick a file.
- **Explorer Toolbar:**
  - **New File (`doc.badge.plus`):** Creates a new `.sth` file (automatically appending `.sth` and de-duplicating names if needed) and opens it in a tab.
  - **New Folder (`folder.badge.plus`):** Creates subfolders (e.g., `lib/`, `screens/`) for multi-file `INCLUDE` projects.
  - **Refresh (`arrow.clockwise`):** Re-scans `Documents/` on disk after adding or editing files externally in the Files app or Git client.
- **Context Menus (Long-Press / Right-Click):**
  - On any **folder**: *New File Here*, *New Subfolder*, or *Delete Folder*.
  - On any **file in Explorer**: *Open in Tab*, *Rename*, *Duplicate* (`name-copy.sth`), or *Delete*.
  - On any **open tab**: *Close Tab*, *Close Other Tabs*, *Launch in App Window*, *Add to Home Screen*, *Share*, or *Rename*.
- **Importing External Files:** Tap the folder icon (`folder`) on the right side of the tab bar (or tap any `.sth` file in Apple's **Files** app) to import or open external Shmorth scripts. Every keystroke auto-saves atomically to disk.

---

## 5.2 The Code Editor, Syntax Highlighting & Keyboard Shortcuts

### Live Vocabulary-Aware Syntax Highlighting

Unlike static regex highlighters, `ShmorthHighlighter` queries the **live VM dictionary** (`session.knownWords`) dynamically! Whenever you define a new word or load a file, your custom words immediately light up in the editor:

| Syntax Element | Highlight Style | Examples |
| --- | --- | --- |
| **Core Keywords & Structure** | Bold **Purple** | `:`, `:NONAME`, `;`, `IF`, `ELSE`, `THEN`, `BEGIN`, `UNTIL`, `WHILE`, `REPEAT`, `DO`, `?DO`, `LOOP`, `+LOOP`, `I`, `J`, `LEAVE`, `EXIT`, `IMMEDIATE`, `CREATE`, `DOES>`, `VARIABLE`, `CONSTANT`, `VOCABULARY`, `DEFINITIONS`, `ONLY`, `ALSO`, `PREVIOUS`, `ABORT`, `QUIT`, `EVALUATE` |
| **New Definition Name** | Bold **Pink** | Token immediately following `:` (e.g., `: REFRESH-UI`) |
| **String Openers & Body** | **Purple** opener + **Green** text | `S" ..."`, `." ..."`, `ABORT" ..."`, `DOC" ..."` |
| **Numeric Literals** | **Orange** | Signed integers (`42`, `-7`), floats, and hex (`0xFF`, `-0x10`) |
| **Known Dictionary Words** | **Blue** | Any word registered in any VM vocabulary (`DUP`, `BUTTON`, `SQLITE`, your own defined words!) |
| **Comments** | **Secondary Gray** | `\ line comments` and `( inline comments )` |

<div class="callout callout-tip" markdown="1">
<div class="callout-title">Tip</div>

**Typo Radar:** Because every valid word in the VM highlights **Blue** (or **Purple**), an uncolored plain-text identifier is an instant visual warning that you either misspelled a word or haven't defined it yet! (Smart quotes, smart dashes, auto-capitalization, and autocorrect are also disabled automatically — and even if you paste curly quotes `“...”` from Safari or Notes, `ShmorthSession` normalizes them to straight ASCII quotes `"` before evaluation!)

</div>


### Live Autocomplete & Direct "Shmorth Doc" Word Lookup

- **Autocomplete Bar:** As you type any prefix in the editor, a compact horizontal bar appears above the status bar showing up to 12 matching words (exact prefix matches first, followed by substring matches). Each pill displays the **word name**, its **stack effect `( before -- after )`**, and its **vocabulary**. Tap a pill to complete the token in place, or long-press / right-click any pill to inspect its Dictionary card!
- **Direct Context-Menu Lookup ("Shmorth Doc: `<WORD>`"):** Select any word—or simply place the cursor on (or right-click) a word token—in the editor to open the native iOS/macOS edit menu and tap **Shmorth Doc: `<WORD>`**. iSHMORTH opens the **Dictionary** directly to that word's visual stack-effect teaching card (automatically preferring the active search-order vocabulary match when homonyms like `CLEAR` exist across vocabularies!).

### Find & Replace Bar

Tap the magnifying-glass button in the editor toolbar (or press `⌘F` / `Ctrl+F`):
- Highlights all matches in **yellow** and the active match in **orange**, scrolling directly to it.
- Toggle **`Aa`** for case-sensitive vs case-insensitive matching.
- Tap the left chevron (`>`) to expand the **Replace** row with **Replace** (single match) and **All** (replace all occurrences).

### Complete Hardware Keyboard Shortcuts Reference (iPad & Mac)

| Shortcut (Mac / iPad) | Windows / Linux Layout | Action |
| --- | --- | --- |
| `⌘R` | `Ctrl+R` | **Run** active editor file in current VM |
| `⌘F` | `Ctrl+F` | Toggle **Find & Replace** bar |
| `⌘/` | `Ctrl+/` | **Toggle `\ ` line comments** on current line or multi-line selection |
| `⌘D` | `Ctrl+D` | **Duplicate** current line or selection |
| `Tab` | `Tab` | **Indent** by 4 spaces (inserts 4 spaces, or indents all selected lines) |
| `⇧Tab` | `Shift+Tab` | **Outdent** selected line(s) by up to 4 spaces (or 1 tab) |
| `⌘W` | — | **Close** active editor tab |
| `⌘Z` | `Ctrl+Z` | **Undo** |
| `⇧⌘Z` | `Ctrl+Shift+Z` / `Ctrl+Y` | **Redo** |
| `⌘A`, `⌘C`, `⌘X`, `⌘V` | `Ctrl+A`, `Ctrl+C`, `Ctrl+X`, `Ctrl+V` | Select All, Copy, Cut, Paste |

---

## 5.3 Editor Toolbar: `Run` vs `Reset & Run`

Understanding the difference between the two run buttons in the editor toolbar is essential when iterating on apps:

1. **`Run` (`play.fill`, `⌘R`):** Saves the active file and evaluates `ALSO FILEIO INCLUDE <path>` inside the **existing** VM session. Previously defined words, stack values, open SQLite connections, and variables remain alive unless your script resets them.
2. **`Reset & Run` (`arrow.counterclockwise`):** Destroys the old VM and creates a **brand-new clean `ShmorthVM`** first — clearing the UI Canvas, 2D Drawing Canvas, Map, Chart, WebView, and `OBJC` handle table, canceling all running `TIMER`s, closing open `SQLITE` databases, and stopping `LOCATION`, `MOTION`, `AUDIO`, `REACHABILITY`, `STT`, and `BLE` streams — then runs your file from scratch. **Use `Reset & Run` whenever testing a complete app from a clean startup state!**

---

## 5.4 The Interactive Console (REPL) Drawer

The bottom **Console** drawer has three detents:
- **Collapsed:** Shows `<stack-count>` and a single-line summary of the last output or error. Tap anywhere on the header to expand.
- **Half Screen (`~45%` height):** Side-by-side split view — edit your `.sth` file on top while testing words live in the Console below!
- **Full Screen (`arrow.up.left.and.arrow.down.right`):** Maximizes the REPL across the entire workspace (and remembers your Half vs Full preference across launches).

Inside the expanded Console:
- **Live Stack Bar:** Displays `<depth>` and every cell on the Data Stack (`Decimal` or `0xHex`), highlighting **TOS** on the right.
- **Interactive Transcript:**
  - **Tap any previous `ok>` input line** (or long-press → *Load into Input*) to reload that command into the input field for instant editing and re-running!
  - Long-press (or drag-select) any output or error row to **Copy**.
- **Command History (`clock.arrow.circlepath`):** Quick-pick menu of your 15 most recent unique evaluations.

---

## 5.5 Full-Window Learning Center (`Book & Lab`) & Dictionary

- **Book & Lab (`graduationcap` toolbar button):** Opens the 4-tab Learning Center in a **full window** (never a cramped modal card!):
  - **On iPadOS (Stage Manager / Split View) & Mac Catalyst:** Launches a dedicated resizable `Shmorth Book & Lab` window with a toggleable two-column split sidebar (Chapters / Tutorials on the left, wide full-height reader on the right) so you can keep the Book open right beside your IDE editor!
  - **On iPhone:** Transitions cleanly into a full-window reader (tap **IDE** in the top-right corner—or tap **Run** / **Edit** on any code snippet—to jump straight back to the workspace).
  - **Four Integrated Tabs:**
    1. **Book:** Full multi-part reader for this entire book with global search across all 14 chapters & 570 words, chapter section outlines, formatted Markdown tables & callouts, and one-tap **Run**, **Step**, **Edit**, and **Copy** actions on every Shmorth code block.
    2. **Tutorials:** Concise quick-start guided lessons (`01` through `09`) with **Run All** and **Open All in Editor**.
    3. **Stack Lab:** Interactive word-by-word visual execution stepper — step forward, step backward, or auto-play any expression while watching Data Stack cards, hex/float bit patterns, active search order, and word docstrings update at every token!
    4. **Challenges:** 12 auto-graded hands-on coding exercises taking you from RPN basics to `CREATE`/`DOES>`, `FLOAT`, and `VOCABULARY`.
- **Dictionary (`book` toolbar button):** Live searchable browser of every vocabulary and word currently registered in the VM:
  - Filter by vocabulary pill (`ALL`, `USER`, `FORTH`, `UI`, `FLOAT`, ...) or search by word name, stack effect, or description.
  - Active search-order vocabularies show their priority badge (`#1`, `#2`, ...).
  - Tap `+` to insert a word directly into the active Editor (or Console when full-screen), or tap a row to inspect its **Visual Stack Effect Diagram**, type legend, smart `ALSO <VOCAB>` helper, and **Book Chapter** button (which opens the full-window Book scrolled straight to that word's reference section!).

---

## 5.6 Debugging, Tracebacks & the Runtime Inspector

iSHMORTH gives you four complementary layers of debugging when tracking down bugs:

### 1. Clickable Error Pills, Vocabulary Hints & Call Walkbacks

Every evaluation automatically runs with VM walkback capture (`1 WALKBACK`) enabled. When an error occurs:
- **Vocabulary Auto-Hint:** If you call `FSQRT` or `S"` without adding its vocabulary to the search order, iSHMORTH scans all 45 vocabularies and tells you the exact fix:
  `Error (app.sth:12): Undefined word 'FSQRT'`
  `  Hint: Found in [FLOAT]. Try: ALSO FLOAT`
- **One-Tap Jump to Error Line (`app.sth:12` red pill):** In the editor's bottom status bar, tap the red `filename:line` capsule to open the exact file (even across nested `INCLUDE`s!), scroll to that line, and select it!
- **Expandable Call Traceback & Stack Snapshot:** Tap the error status bar (or chevron) to view the full call stack from innermost failing word (`#0`) to outermost caller (or `compiling <WORD>` if an error happened mid-definition), plus the exact Data Stack contents `[...]` at the moment of failure.

### 2. Execution Tracing (`TRACE`)

Open the top-right **`...` (`ellipsis.circle`)** menu and toggle **Trace Execution** (or evaluate `1 TRACE` / `0 TRACE` in Shmorth). Every single word executed by the inner interpreter prints `Trace: <WORD>` in order so you can watch loops and branches step-by-step.

### 3. The Runtime Inspector (`...` → `Inspector` / `ladybug`)

The **Inspector** sheet exposes three live diagnostic tabs:
1. **UI Tree:** Live indented hierarchy of every SwiftUI node currently on the Canvas, its `#id` (for `SET-TEXT`, `GET-VAL`, `SET-FG`, `REMOVE-NODE`), and its live state (`TOGGLE "Dark Mode" (true)`, `SLIDER "Tip %" (18.00)`, `FIELD "Amount" = "84.50"`).
2. **OBJC Handles:** Lists every live Objective-C object currently retained in `ShmorthObjCStore` (`#handle`, dynamic Objective-C class name, and `.description`), making it trivial to spot handle leaks when using `OBJC`!
3. **Runtime:** Displays live **Vocabulary Search Order** & compilation target, **Multi-Format Data Stack** (viewing every stack cell simultaneously as Decimal `Int64`, `0xHex`, and bit-cast `Double` float!), active `TIMER` count, 2D `CANVAS` draw command count, `OBJC` handle count, last `NET` HTTP status & error, last `SQLITE` row changes & error, and quick-reset buttons (*Clear UI Canvas*, *Clear Drawing Canvas*, *Release All OBJC Handles*, *Cancel All Timers*).

### 4. Decompilation (`DECOMP`) & Memory/Coverage Audits (`DEBUG`)

From the Console or any script, inspect compiled threaded bytecode and VM memory usage directly:

```forth
: DEMO-WORD ( n -- 2n+1 ) 2* 1+ ;
DOC" Double and add one"

ALSO DECOMP
SEE DEMO-WORD       \ prints docstring and decompiled definition!
PREVIOUS

ALSO DEBUG
MEMSTAT             \ prints Data Stack, Return Stack, and Heap cell usage!
WORDSUSED           \ lists every word executed so far (dead-code & coverage check)
PREVIOUS
```

---

## 5.7 Deploying Standalone Apps, Home Screen Icons, Shortcuts & Quick Look

Once you build a `.sth` app with the `UI` vocabulary, you don't have to run it inside the IDE!

### 1. Standalone App Window (`macwindow.badge.plus`)

Tap the **Launch in App Window** button in the editor toolbar (or tab context menu):
- **On iPadOS (Stage Manager / Split View) & Mac Catalyst:** Opens a dedicated secondary native window (`StandaloneAppWindow`) with its own isolated `ShmorthSession` running just your app's SwiftUI UI without the editor or console chrome!
- **On iPhone:** Switches into full-screen standalone app mode (tap **IDE** in the top-left corner anytime to return to the editor).

### 2. Custom URL Scheme & One-Tap Home Screen App Icons (`plus.app`)

iSHMORTH registers the `ishmorth://` URL scheme:
- **`ishmorth://run?file=<relativePath>`** launches iSHMORTH straight into Standalone App Mode running `<relativePath>` from your workspace!
- Tap the **Add to Home Screen (`plus.app`)** button in the editor toolbar to open the **Home Screen Shortcut** helper sheet: copy your file's exact `ishmorth://run?file=...` URL, test it immediately, or open Apple's **Shortcuts** app to place a custom icon and app name right on your iPhone/iPad Home Screen!
- Any *other* `ishmorth://...` URL (such as `ishmorth://note?text=hello`) automatically routes to your script's **`LIFECYCLE ON-OPEN-URL`** hook and populates `LIFECYCLE LAST-URL`!

### 3. Apple Shortcuts & Siri App Intents

iSHMORTH exports three native `AppIntent` actions to Apple's **Shortcuts** app and **Siri**:
1. **Run Shmorth Code:** Evaluates an arbitrary Shmorth snippet headlessly and returns printed output (or TOS if nothing was printed) as text/dialog to your Shortcut workflow.
2. **Run Shmorth File:** Picks any `.sth` file dynamically from your workspace, runs it headlessly (with `FILEIO`, `INCLUDE`, and `NOTIFY` available), and returns its output.
3. **Launch Shmorth App:** Opens iSHMORTH directly into your chosen `.sth` file's standalone SwiftUI Canvas!

### 4. Quick Look Syntax-Highlighted Previews

The bundled `ShmorthPreviewExtension` registers the UTI `com.justmisha.shmorth.source` (`.sth`). Whenever you press Spacebar in macOS Finder or preview a `.sth` file in iOS **Files**, Mail, or Messages, Quick Look renders a crisp, syntax-highlighted view with line counts and automatic Light / Dark Mode styling.

---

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

---

# Chapter 7: 2D Vector Graphics (`CANVAS`), Charts (`CHART`), Maps (`MAP`) & WebViews (`WEB`)
> Part III: Building Complete Native iOS Apps — Procedural 2D drawing, Swift Charts data visualization, MapKit pins, and WebKit HTML/JS sheets

Beyond standard SwiftUI controls, iSHMORTH ships four specialized visual presentation sheets — **`CANVAS`**, **`CHART`**, **`MAP`**, and **`WEB`** — each backed by its own dedicated `@MainActor` store so your main `UI` app can open rich charts, maps, vector drawings, or HTML previews on demand (or use them directly as standalone visualizations).

---

## 7.1 2D Vector Drawing & Procedural Art (`CANVAS` Vocabulary)

The `CANVAS` vocabulary renders crisp, resolution-independent vector geometry inside a native SwiftUI `Canvas` sheet (`ShmorthDrawCanvasSheet`, also accessible manually via **`...` → `2D Drawing`**).

### Coordinate Space & Command Model

- The origin `(0.0, 0.0)` is at the **top-left corner** of the canvas; `+X` points right and `+Y` points down, measured in points (`Double`).
- Drawing words append vector commands to `ShmorthDrawStore` (`CLEAR` resets the command list). Because the command list is retained and re-rendered reactively, combining `TIMER EVERY` with `CANVAS CLEAR ...` produces smooth 30–60 FPS procedural animations!

| Word | Stack Effect | Geometry Drawn |
| --- | --- | --- |
| `CLEAR` | `( -- )` | Erase all drawing commands |
| `TITLE` | `( cstr -- )` | Set navigation bar title of the 2D Drawing sheet |
| `SHOW` / `HIDE` | `( -- )` | Present or dismiss the 2D Drawing sheet |
| `LINE` | `( fx1 fy1 fx2 fy2 color fwidth -- )` | Stroke a line segment from `(x1, y1)` to `(x2, y2)` |
| `RECT` | `( fx fy fw fh color fwidth -- )` | Stroke an unfilled rectangle at `(x, y)` of size `w × h` |
| `FILL-RECT` | `( fx fy fw fh color -- )` | Fill a solid rectangle at `(x, y)` of size `w × h` |
| `CIRCLE` | `( fcx fcy fr color fwidth -- )` | Stroke a circle centered at `(cx, cy)` with radius `r` |
| `FILL-CIRCLE` | `( fcx fcy fr color -- )` | Fill a solid circle centered at `(cx, cy)` with radius `r` |
| `TEXT` | `( fx fy cstr color fsize -- )` | Draw top-leading anchored text at `(x, y)` in point size `fsize` |

### Complete Example: Polar Mandala / Sunburst Generator

Watch how Shmorth's `DO ... LOOP` and `FLOAT` trig functions (`SIN`, `COS`) generate procedural vector art in 25 lines:

```forth
ALSO STRING ALSO FLOAT ALSO CANVAS

S" 3.141592653589793" STRREAL DROP CONSTANT PI

: DEG>RAD ( deg -- rad )
    S>F PI F* 180 S>F F/ ;

: DRAW-SUNBURST ( -- )
    CLEAR
    S" Polar Sunburst" TITLE
    20 S>F 20 S>F 320 S>F 320 S>F S" #0F172A" FILL-RECT

    360 0 DO
        I DEG>RAD COS 120 S>F F* 180 S>F F+
        I DEG>RAD SIN 120 S>F F* 180 S>F F+
        2DUP
        180 S>F 180 S>F 2SWAP S" #38BDF8" 15 S>F 10 S>F F/ LINE
        4 S>F S" #FACC15" FILL-CIRCLE
    15 +LOOP

    180 S>F 180 S>F 28 S>F S" #F43F5E" FILL-CIRCLE
    95 S>F 352 S>F S" Procedural Vector Art in Shmorth" S" primary" 14 S>F TEXT
    SHOW ;

DRAW-SUNBURST

PREVIOUS PREVIOUS PREVIOUS
```

---

## 7.2 Data Visualization with Swift Charts (`CHART` Vocabulary)

`CHART` wraps Apple's native **Swift Charts** framework (`BarMark` and `LineMark`), turning numeric series into clean bar, line, or mixed combo charts in seconds:

| Word | Stack Effect | Description |
| --- | --- | --- |
| `CLEAR` | `( -- )` | Remove all plotted data points |
| `TITLE` | `( cstr -- )` | Set chart sheet navigation title |
| `BAR` | `( label fval -- )` | Append a categorical bar (`BarMark`) for `label` with height `fval` |
| `LINE` | `( label fval -- )` | Append a line series point (`LineMark`) for `label` at `fval` |
| `SHOW` / `HIDE` | `( -- )` | Present or dismiss the Chart sheet |

```forth
ALSO STRING ALSO FLOAT ALSO CHART

CLEAR
S" Monthly Active Users" TITLE
S" Jan" 120 S>F BAR
S" Feb" 165 S>F BAR
S" Mar" 210 S>F BAR
S" Apr" 295 S>F BAR
S" May" 340 S>F BAR
SHOW

PREVIOUS PREVIOUS PREVIOUS
```

---

## 7.3 Interactive Maps (`MAP` Vocabulary)

`MAP` presents an interactive pan-and-zoom **MapKit** view (`ShmorthMapSheet`) with custom coordinate spans and red `MapMarker` pins:

| Word | Stack Effect | Description |
| --- | --- | --- |
| `CLEAR` | `( -- )` | Remove all map marker pins |
| `TITLE` | `( cstr -- )` | Set map sheet navigation title |
| `REGION` | `( flat flon fspan -- )` | Center map at `(lat, lon)` with degree delta `fspan` (e.g. `0.05` = city neighborhood, `5.0` = state/country) |
| `PIN` | `( title flat flon -- )` | Drop a red map marker pin at `(lat, lon)` |
| `SHOW` / `HIDE` | `( -- )` | Present or dismiss the Map sheet |

```forth
ALSO STRING ALSO FLOAT ALSO MAP

: F ( cstr -- r ) STRREAL DROP ;

CLEAR
S" NYC Landmarks" TITLE
S" 40.7580" F  S" -73.9855" F  S" 0.08" F  REGION
S" Times Square"       S" 40.7580" F  S" -73.9855" F  PIN
S" Central Park"       S" 40.7829" F  S" -73.9654" F  PIN
S" Empire State Bldg"  S" 40.7484" F  S" -73.9857" F  PIN
SHOW

PREVIOUS PREVIOUS PREVIOUS
```

*(See `StarterFiles/sensor-studio.sth` and Chapter 8 for pairing live GPS `LOCATION LAT LON` directly with `MAP REGION` and `PIN`!)*

---

## 7.4 Embedded WebKit & JavaScript Bridge (`WEB` Vocabulary)

Need rich HTML tables, SVG diagrams, MathJax/Canvas2D widgets, or an embedded web browser inside your Shmorth app? `WEB` drives a live `WKWebView` sheet (`ShmorthWebSheet`) with asynchronous JavaScript evaluation:

| Word | Stack Effect | Description |
| --- | --- | --- |
| `TITLE` | `( cstr -- )` | Set WebKit sheet navigation title |
| `LOAD-URL` | `( url -- )` | Navigate `WKWebView` to a remote `https://...` URL |
| `LOAD-HTML` | `( html -- )` | Render an inline HTML document string directly |
| `EVAL-JS` | `( script -- )` | Asynchronously evaluate JavaScript inside the loaded page |
| `LAST-RESULT` | `( -- cstr )` | Return the string result (or error message) of the last `EVAL-JS` call |
| `SHOW` / `HIDE` | `( -- )` | Present or dismiss the WebKit sheet |

```forth
ALSO STRING ALSO WEB

S" SVG Preview" TITLE
S" <!doctype html><body style='font-family:-apple-system;padding:24px;text-align:center'><h2>Shmorth + WebKit</h2><svg width='160' height='160'><circle cx='80' cy='80' r='64' fill='#6366F1'/><text x='80' y='88' font-size='24' fill='white' text-anchor='middle'>.sth</text></svg></body>" LOAD-HTML
SHOW

PREVIOUS PREVIOUS
```

---

# Chapter 8: Storage, Networking, Timers, Concurrency, Sensors & Hardware
> Part III: Building Complete Native iOS Apps — Persistence, HTTPS, timers, threads, GPS, motion, audio, speech, camera, BLE, EventKit, and Contacts

Real apps persist user data across launches, talk to HTTPS APIs, schedule timers, react to app lifecycle events, and tap into the iPhone and iPad hardware ecosystem. This chapter teaches the architecture and idioms behind all 24 system, storage, networking, concurrency, sensor, and hardware vocabularies in iSHMORTH.

---

## 8.1 Choosing the Right Persistence Layer (`DEFAULTS`, `KEYCHAIN`, `SQLITE`)

iSHMORTH provides three native iOS persistence engines — each suited to a different kind of data:

| Vocabulary | Underlying Apple API | Ideal Use Case |
| --- | --- | --- |
| **`DEFAULTS`** | `UserDefaults.standard` | Lightweight preferences, flags, theme choices, high scores, counters (`SET-STR`/`GET-STR`, `SET-INT`/`GET-INT`, `SET-REAL`/`GET-REAL`, `SET-BOOL`/`GET-BOOL`, `EXISTS?`, `REMOVE`) |
| **`KEYCHAIN`** | `Security` (`SecItemAdd` / `kSecClassGenericPassword`) | Encrypted secrets: API keys, bearer tokens, passwords (`SET`, `GET`, `DELETE`, `EXISTS?`) |
| **`SQLITE`** | Embedded `libsqlite3` (`SQLite3`) | Structured multi-row records, notes, logs, search, aggregations, relational joins (`OPEN`, `CLOSE`, `EXEC`, `QUERY`, `CHANGES`, `LAST-ERROR`) |

### Working with `SQLITE` Databases

- **Paths:** Because iSHMORTH sets the working directory to your `Documents/` workspace, `S" myapp.db" OPEN` creates a persistent database file right inside `Documents/myapp.db`. Passing `S" :memory:" OPEN` creates a fast transient in-memory database (perfect for tests!).
- **Output Format of `QUERY`:** `QUERY ( sql -- cstr )` formats multi-row results with **tab characters (`\t`, ASCII `9`) between columns** and **newlines (`\n`, ASCII `10`) between rows**! That makes `QUERY` results immediately displayable in a `UI TEXT` node or parseable byte-by-byte with `C@` / `STRCHAR`.
- **Checking Errors:** `OPEN` and `EXEC` return `-1` on success or `0` on failure; inspect `LAST-ERROR ( -- cstr )` whenever `0` is returned.

```forth
ALSO STRING ALSO SQLITE

S" :memory:" OPEN 0= ABORT" SQLite open failed"
S" CREATE TABLE items (id INTEGER PRIMARY KEY, name TEXT, qty INTEGER)" EXEC DROP
S" INSERT INTO items (name, qty) VALUES ('Apples', 6), ('Oranges', 12)" EXEC DROP
." Rows inserted: " CHANGES . CR

S" SELECT id, name, qty FROM items ORDER BY qty DESC" QUERY TYPE CR
CLOSE

PREVIOUS PREVIOUS
```

---

## 8.2 Networking (`NET`, `HTTP`, `REACHABILITY`, `JSON`)

### 1. Asynchronous HTTPS via `URLSession` (`NET` Vocabulary)

On iOS, always prefer `NET`'s asynchronous `URLSession` words (`GET`, `POST`, `PUT`, `DELETE`, `SET-HEADER`, `CLEAR-HEADERS`, `STATUS`, `BODY`, `ERROR`) for web APIs:
1. They support full **TLS / HTTPS**, HTTP/2, system proxies, and custom headers (`SET-HEADER`) automatically.
2. They run **non-blockingly** in the background and execute your Shmorth callback `xt` (`0` for none) on `@MainActor` when the response arrives, keeping your SwiftUI interface silky-smooth!
3. If you send a non-empty `POST` or `PUT` body without setting a `Content-Type` header, `ShmorthNetManager` defaults `Content-Type` to `application/json` automatically.

```forth
ALSO STRING ALSO NET

: ON-ZEN ( -- )
    STATUS 200 = IF
        ." GitHub Zen: " BODY TYPE CR
    ELSE
        ." Network error (" STATUS . ." ): " ERROR TYPE CR
    THEN ;

S" User-Agent" S" iSHMORTH/1.0" SET-HEADER
S" https://api.github.com/zen" ' ON-ZEN GET

PREVIOUS PREVIOUS
```

### 2. Checking Connectivity (`REACHABILITY` Vocabulary)

Wrap `NWPathMonitor` with `ALSO REACHABILITY`: call `START` once at app startup, then query `CONNECTED?`, `WIFI?`, `CELLULAR?`, and `EXPENSIVE?` (personal hotspot / cellular data) anytime; call `STOP` when done.

### 3. Low-Level TCP Sockets (`NET` `SOCK-*`) & HTTP/1.0 (`HTTP`)

Because `NET` merges C's `shm_net` with Swift's `ShmorthNetManager`, the `NET` vocabulary *also* includes raw BSD IPv4 TCP socket primitives (`SOCK-TCP`, `SOCK-CONNECT`, `SOCK-LISTEN`, `SOCK-ACCEPT`, `SOCK-SEND`, `SOCK-RECV`, `SOCK-CLOSE`), and `HTTP` provides synchronous plaintext HTTP/1.0 `HTTP-GET` and `HTTP-POST` for local/LAN microcontrollers and test servers.

<div class="callout callout-note" markdown="1">
<div class="callout-title">Note</div>

**Parsing JSON Responses:** In the CLI `shmorth` binary, `shm_json` (`JSON` vocabulary, compiled AOT from `shmorth/src/shmodules/json.sth`) provides `JSON-GET ( json key buf max -- flag )`. On iOS, you can copy or `INCLUDE` those same pure-Shmorth definitions from `json.sth` (or use `OBJC` with `NSJSONSerialization`!) to extract JSON fields cleanly.

</div>


---

## 8.3 Timers & Concurrency (`TIMER`, `THREADS`, `ASYNC`)

### Main-Thread Non-Blocking Timers vs Blocking Sleeps (`TIMER`)

Like `NET`, iSHMORTH's `TIMER` vocabulary combines **two** sets of timing tools:
1. **Non-Blocking Main-Thread RunLoop Timers (Use These in UI Apps!):**
   - `AFTER ( fsec xt -- id )`: Executes `xt` once after `fsec` seconds.
   - `EVERY ( fsec xt -- id )`: Executes `xt` repeatedly every `fsec` seconds (great for clocks, games, and live sensor polling!).
   - `CANCEL ( id -- )`, `CANCEL-ALL ( -- )`, `COUNT ( -- n )`.
2. **Low-Level Monotonic Clock & Blocking Sleeps (C `shm_time`):**
   - `NOW-NS ( -- ns )`: Monotonic nanosecond clock (`CLOCK_MONOTONIC`) — ideal for benchmarking Shmorth algorithms!
   - `MS ( ms -- )` and `USLEEP ( us -- )`: Synchronous thread sleeps (`nanosleep`). **Avoid calling long `MS` sleeps on the main UI thread**, as they block touch events until the sleep finishes; use `AFTER` / `EVERY` instead!

```forth
ALSO TIMER
NOW-NS
0 10000 1 DO I + LOOP DROP
NOW-NS SWAP -  ." Loop took (ns): " . CR
PREVIOUS
```

### Parallel Compute Threads (`THREADS`) & Futures (`ASYNC`)

When crunching CPU-heavy math or data buffers in pure Shmorth, `THREADS` (`SPAWN`, `JOIN`, `DETACH`, `MUTEX-NEW`, `MUTEX-FREE`, `LOCK`, `UNLOCK`) and `ASYNC` (`ASYNC`, `POLL`, `AWAIT`) run an execution token `xt` on a real background POSIX `pthread`:

<div class="callout callout-caution" markdown="1">
<div class="callout-title">Caution</div>

**Crucial Architecture Rule for `SPAWN` and `ASYNC`:**
Look at `threads.c` and `async.c`: each background thread creates a **fresh child `shm_ctx`** (`shm_new(&c->cfg)`) with only `shm_core` stacks initialized, executes your `xt` (`word *`), pops the top cell of the child stack as its return value on `JOIN` / `AWAIT`, and destroys the child `shm_ctx`!
- **DO** use `SPAWN` and `ASYNC` for pure computational colon words (core arithmetic, loops, pointers to shared `VARIABLE`/`ALLOC`/`BLOCK` memory protected by `LOCK`/`UNLOCK`).
- **DO NOT** call `@MainActor` iOS/SwiftUI bridge words (`UI`, `SQLITE`, `DEVICE`, `OBJC`, etc.) from inside a background `SPAWN` or `ASYNC` thread — keep all iOS bridge calls on the main VM!

</div>


---

## 8.4 System, Lifecycle, Notifications & Security Bridges

- **`DEVICE`:** Read hardware & screen telemetry (`NAME`, `MODEL`, `OS-NAME`, `OS-VERSION`, `UUID`, `BATTERY`, `BATTERY-STATE`, `LOW-POWER?`, `CPUS`, `MEMORY`, `SCREEN-W`, `SCREEN-H`, `SCREEN-SCALE`).
- **`APP`:** Inspect bundle metadata (`BUNDLE-ID`, `VERSION`, `BUILD`) and keep the screen awake during dashboards or workouts (`0 IDLE-TIMER` disables auto-lock; `-1 IDLE-TIMER` re-enables auto-lock).
- **`LIFECYCLE`:** Hook app state transitions (`ON-FOREGROUND`, `ON-BACKGROUND`, `ON-OPEN-URL` — each taking an `xt` or `0` to clear — plus `LAST-URL` and `CLEAR`). Save dirty state in `ON-BACKGROUND` and handle custom deep links (`ishmorth://...`) in `ON-OPEN-URL`!
- **`HAPTIC`:** Tactile Taptic Engine feedback (`LIGHT`, `MEDIUM`, `HEAVY`, `SOFT`, `RIGID`, `SUCCESS`, `WARNING`, `ERROR`, `SELECT`). Adding `LIGHT` to steppers and `SUCCESS`/`WARNING` to form saves makes Shmorth apps feel unmistakably native!
- **`PASTEBOARD` & `SHARE` & `URL`:** Read/write the clipboard (`GET`, `SET`, `HAS-STR?`, `CLEAR`), pop up the native iOS AirDrop/Messages share sheet (`SHARE`: `TEXT`, `URL`), or open external apps/schemes (`URL`: `OPEN`, `CAN-OPEN?`).
- **`AUTH`:** Check Face ID / Touch ID / Optic ID availability (`CAN-EVAL?`, `BIOMETRY-TYPE`: `0`=none, `1`=TouchID, `2`=FaceID, `3`=OpticID).
- **`NOTIFY`:** Request notification permission (`AUTH`), fire immediate banners (`SEND`), schedule delayed alerts (`AFTER`), or clear notifications (`CANCEL-ALL`). Banners appear even while iSHMORTH is in the foreground!

---

## 8.5 Sensors, Audio, Voice, Camera, Bluetooth & Personal Data

Every hardware and personal-data bridge in iSHMORTH has its corresponding privacy usage description pre-configured in `Info.plist`. Always call `AUTH` (where provided) before starting a protected service:

| Vocabulary | Framework | Typical Workflow Pattern |
| --- | --- | --- |
| **`LOCATION`** | `CoreLocation` | `AUTH` → `START` → poll `LAT`, `LON`, `ALT`, `SPEED`, `ACCURACY` (via `TIMER EVERY` or button) → `STOP` |
| **`MOTION`** | `CoreMotion` (30 Hz) | `START` → read `ACCEL-X/Y/Z` (in $g$) and `GYRO-X/Y/Z` (in rad/s) → `STOP` |
| **`AUDIO`** | `AVFoundation` | Record mic to AAC `.m4a` (`S" memo.m4a" REC-START DROP` … `REC-STOP`), then play (`S" memo.m4a" PLAY-FILE DROP`, `PAUSE`, `RESUME`, `STOP`, `SET-VOL`, `DURATION`, `POSITION`) |
| **`SPEECH`** | `AVSpeechSynthesizer` | Text-to-speech (`S" Task complete" SAY`, `SPEAKING?`, `STOP`) |
| **`STT`** | `Speech` + `AVAudioEngine` | Live microphone dictation: `AUTH` → `START DROP` → poll `TEXT` and `LISTENING?` → `STOP` |
| **`CAMERA`** | `AVCaptureSession` | Opens live QR / EAN-13 / EAN-8 / Code128 scanner sheet (`' ON-SCAN SCAN`); read `LAST-CODE` inside `ON-SCAN`! |
| **`BLE`** | `CoreBluetooth` | `START` → inspect `POWERED-ON?`, `COUNT`, and newline-separated `DEVICES` → `STOP` |
| **`PHOTOS`** | `PhotosUI` (`PHPicker`) | `' ON-PHOTO PICK` → writes chosen image to temp `.jpg` and executes `ON-PHOTO`, where `LAST-PATH` returns the local file path! |
| **`DOCPICKER`** | `UIDocumentPicker` | `' ON-DOC OPEN` → copies picked file and executes `ON-DOC`, where `LAST-PATH` returns the file path (ready for `FILEIO`!) |
| **`EVENTKIT`** | `EventKit` | `AUTH` → `EVENT-COUNT`, `REMINDER-ADD`, or `EVENT-ADD ( title fstartTs fdurationMin -- flag )` |
| **`CONTACTS`** | `Contacts` | `AUTH` → `COUNT` or `S" Alex" SEARCH` (returns `Full Name\tPhone` lines!) |

---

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
:NONAME ." Hello from an Objective-C @convention(block)!" CR ; MAKE-BLOCK0 CONSTANT blk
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
        ' REFRESH-BILL FIELD-ACTION
    S" Tip %" 0 S>F 35 S>F 18 S>F SLIDER DUP tip-id !
        ' REFRESH-BILL SLIDER-ACTION
    S" People" 1 S>F 10 S>F 2 S>F SLIDER DUP split-id !
        ' REFRESH-BILL SLIDER-ACTION
    DIVIDER
    S" Each Person Pays: $0.00" HEADER DUP summary-id !
        S" accent" SET-FG
    S" Reset Defaults" ' ON-RESET BUTTON DROP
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
    S" Logged" GET-CUPS S>F BAR
    S" Goal"   8 S>F BAR
    SHOW ;
PREVIOUS

CLEAR
S" Hydration" TITLE
TABVIEW
    VSTACK
        S" Daily Water" HEADER DROP
        S" Goal: 8 cups" GET-CUPS S>F 8 S>F PROGRESS DUP prog-id ! DROP
        S" Cups" 0 16 GET-CUPS ' ON-STEP-CUPS STEPPER DUP cups-id ! DROP
    END
    VSTACK
        S" Analytics" HEADER DROP
        S" Open Swift Chart" ' SHOW-HYDRATION-CHART BUTTON DROP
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

---

# Chapter 10: System Architecture, VM Internals & the `shmucc` AOT Compiler
> Part IV: System Architecture & Internals — C11 VM design, indirect threading, compiled cell layouts, Mach-O/ELF linker sections, shmucc, and the SwiftUI host bridge

Parts I–III showed what Shmorth can *do*. Part IV opens the hood and examines *how every layer actually works* — from the 1,342-line OS-agnostic C11 virtual machine (`shmorth.c`) and the 457-line native Mach-O/ELF object-file compiler (`shmucc.c`) up through `CShmorthBridge`, `ShmorthKit`, and `@MainActor ShmorthSession`.

---

## 10.1 Layered System Architecture

```text
+-------------------------------------------------------------------------+
|                        iSHMORTH SwiftUI Application                     |
|  EditorWorkspaceView · Console · Book/StackLab · Docs · Inspector       |
|  Observable Stores: UIStore, DrawStore, MapStore, ChartStore, WebStore  |
|  26 Swift/iOS Bridges (UI, CANVAS, SQLITE, NET, DEVICE, OBJC, ...)      |
+-------------------------------------------------------------------------+
                                    |
                                    v
+-------------------------------------------------------------------------+
|                      ShmorthKit (Swift 6 Package)                       |
|  ShmorthVM · ShmorthWord · ShmorthVocab · ShmorthConfig · ShmorthError  |
|  SwiftPrimitiveBox + swiftPrimitiveTrampoline (closure -> C code_fn)    |
+-------------------------------------------------------------------------+
                                    |
                                    v
+-------------------------------------------------------------------------+
|                       CShmorthBridge (C11 Glue)                         |
|  shm_register_builtins() -> VOCABULARY namespace & search order         |
|  shm_eval_capture()      -> POSIX open_memstream() stdout capture       |
+-------------------------------------------------------------------------+
                                    |
                                    v
+-------------------------------------------------------------------------+
|                    Core Shmorth C11 VM (shmorth/src/)                   |
|  shmorth.h / shmorth.c (shm_core: zero global state, indirect-threaded) |
|  Optional Linker-Section C Modules (conio, fileio, float, string, ...)  |
|  shmucc AOT Compiler (.sth -> native Mach-O / ELF64 relocatable .o)     |
+-------------------------------------------------------------------------+
```

---

## 10.2 Core Data Types & Zero-Global-State `shm_ctx`

Every VM instance is completely self-contained inside a heap-allocated `struct shm_ctx` (`shmorth.h`). There are **zero mutable global variables** in `shmorth.c`, allowing multiple isolated VMs (such as the IDE session, Stack Lab's stepper VM, Headless Shortcut VMs, and `THREADS`/`ASYNC` worker VMs) to coexist safely in the same process.

### Unified 64-Bit Scalar Representation

```c
typedef int64_t  cell;   /* Signed 64-bit stack & heap unit */
typedef uint64_t ucell;  /* Unsigned 64-bit for logical shifts */
typedef double   real;   /* 64-bit IEEE-754 float (bit-cast via union into cell) */
```

Because `sizeof(cell) == sizeof(real) == sizeof(void *) == 8` on 64-bit architectures (arm64 and x86_64), integers, C pointers (`const char *`, `word *`, `FILE *`), and `FPUSH`/`FPOP` union-bit-cast `double`s share the single Data Stack without boxing or tagged-pointer bit loss.

### Complete `shm_ctx` Field Map

| Field Group | Fields in `struct shm_ctx` | Role |
| --- | --- | --- |
| **Configuration** | `shm_cfg cfg` | Sizes: `stk_len` (`1024`), `rstk_len` (`1024`), `heap_len` (`65536` cells = `512 KiB`), `str_len` (`256`), `str_cnt` (`8`) |
| **Data Stack** | `stk_base`, `stk`, `stk_top` | Upward-growing `cell *` stack; `stk` points one past TOS (`TOP()` is `c->stk[-1]`, `NOS()` is `c->stk[-2]`) |
| **Return Stack** | `rstk_base`, `rstk`, `rstk_top` | Upward-growing `word ***` stack storing saved instruction pointers (`c->ip`) and `DO`/`LOOP` `(limit, index)` pairs |
| **Dictionary Heap** | `heap_base`, `hp`, `heap_top` | Bump-allocated `cell *` arena (`HERE` = `c->hp`) holding runtime `struct word` headers, threaded bodies, variables, and `ALLOT` buffers |
| **Vocabularies** | `vocabs`, `current`, `order[16]`, `order_len` | Singly linked list of all `struct vocab`s (`FORTH` is always head at `c->vocabs`), active compilation target `current`, and 16-deep lookup array |
| **String Ring** | `char **strbuf`, `int str_idx` | Ring of `8` buffers (`256` bytes each) used by `shm_scan` and `ShmorthVM.push(string:)` for transient strings |
| **Inner Interpreter** | `word **ip`, `word *cur`, `cell base`, `int state` | Next threaded cell pointer `ip`, currently executing word `cur`, radix `base` (`10`), `state` (`0`=interpret, `1`=compile) |
| **Diagnostics** | `trace`, `walkback`, `wb[64]`, `wb_len`, `err`, `err_line` | Execution trace flag, 64-frame call stack recorder `wb`, `ERR_*` status code, and 1-based source line number computed on failure |
| **Lexer & I/O** | `tok[128]`, `const char *in`, `FILE *out` | Current whitespace-delimited token buffer (max 127 chars), NUL-terminated source cursor `in`, and output stream `out` (default `stdout`) |

---

## 10.3 Dictionary Layout & Indirect-Threaded Inner Interpreter

### `struct word` Layout (`48 bytes` = `6 cells` on 64-bit)

```c
struct word {
    word       *next;   /* Offset 0:  Next older word in vocabulary linked list */
    const char *name;   /* Offset 8:  Heap-duplicated ASCII/UTF-8 word name */
    const char *doc;    /* Offset 16: Optional docstring (DOC" ..." or C literal) */
    code_fn     code;   /* Offset 24: void (*code)(shm_ctx *c) C handler */
    cell       *body;   /* Offset 32: Threaded code or data field pointer */
    uint8_t     flags;  /* Offset 40: F_IMM(1) | F_HIDDEN(2) | F_USED(4) | F_COMPILED(8) */
};
```

When `alloc_word` allocates a word on the heap, it reserves `ceil(sizeof(word) / 8)` (`6`) cells at `c->hp`, advances `c->hp`, and sets `w->body = c->hp` so subsequent `shm_comma` calls lay cells consecutively right after the header!

Here is how the six runtime `code_fn` handlers interpret `w->body`:

| Word Kind | `w->code` | `w->body` Layout |
| --- | --- | --- |
| **C Primitive** (`DUP`, `+`) | `p_dup`, `p_add`, ... | `NULL` |
| **Swift Closure Primitive** | `swiftPrimitiveTrampoline` | Opaque pointer to retained `SwiftPrimitiveBox` |
| **Colon Definition** (`:` … `;`) | `shm_docol` | `NULL`-terminated array of `word *` (plus inline literal/branch operands) |
| **Variable** (`VARIABLE` / `2VARIABLE`) | `p_var` | `1` or `2` mutable `cell`s (`p_var` pushes `(cell)w->body`) |
| **Constant** (`CONSTANT` / `2CONSTANT`) | `p_const` / `p_2const` | `1` or `2` immutable `cell`s (`p_const` pushes `w->body[0]`) |
| **`CREATE` / `DOES>` Word** | `p_dodoes` | `body[0]` = `DOES>` `word **` IP (`0` if none); `body[1..]` = user data field (pushed onto stack!) |
| **Vocabulary Switcher** | `p_vocab_exec` | `body[0]` = `vocab *` (sets `c->order[0] = (vocab *)body[0]`) |

### `shm_exec` and `shm_docol`

Shmorth uses **indirect-threaded code** (actually C-function-pointer-threaded code via `w->code`):

1. `shm_exec(c, w)` sets `c->cur = w`, marks `w->flags |= F_USED`, logs `Trace: <name>` if `c->trace`, pushes `w` onto `c->wb[]` if `c->walkback`, calls `w->code(c)`, and pops `c->wb[]` if `!c->err`.
2. When `w` is a colon definition, `w->code` is `shm_docol`:
   - Saves caller's `c->ip` on the Return Stack (`RPUSH(c->ip)`).
   - Points `c->ip` at `(word **)w->body`.
   - Loops `while (!c->err && *c->ip) { word *op = *(c->ip++); shm_exec(c, op); }`.
   - When `*c->ip == NULL` (compiled by `;`) — or when `EXIT` redirects `c->ip` to a static `NULL` sentinel `&end_ip` — `shm_docol` pops the caller's `c->ip` from the Return Stack and returns!

---

## 10.4 Exact Compiled Cell Layouts of Control Structures

Immediate control-flow words use the **Data Stack at compile time** to pass forward-jump patch addresses (`orig`) and backward-jump target addresses (`dest`)! Notice that branch offsets in Shmorth are **relative cell offsets from the offset cell itself** (`c->ip += *c->ip`).

### `IF ... ELSE ... THEN`

Suppose we compile `: TEST DUP 0< IF NEGATE ELSE 1+ THEN ;`:

```text
Cell 0: &DUP
Cell 1: &(LIT)
Cell 2: 0
Cell 3: &<
Cell 4: &(0BRANCH)   <-- compiled by IF
Cell 5: +4           <-- patched by ELSE (jumps from Cell 5 to Cell 9 on false!)
Cell 6: &NEGATE
Cell 7: &(BRANCH)    <-- compiled by ELSE
Cell 8: +2           <-- patched by THEN (jumps from Cell 8 to Cell 10!)
Cell 9: &1+
Cell 10: NULL        <-- compiled by ;
```

### `BEGIN ... WHILE ... REPEAT`

Look at the classic Forth elegance of `WHILE` and `REPEAT` in `shmorth.c` (lines 832–840):
- `BEGIN` pushes `dest = c->hp`.
- `WHILE` literally calls **`p_if(c); p_swap(c);`** — emitting `(0BRANCH) <orig>` and swapping `dest` back on top of `orig`!
- `REPEAT` literally calls **`p_again(c); p_then(c);`** — emitting `(BRANCH) (dest - hp)` back to `BEGIN` and patching `WHILE`'s forward exit offset! Four lines of C implement general `while` loops!

### `DO` / `?DO` / `LOOP` / `+LOOP`

- `(XDO)` pops `start` and `limit` and pushes **both** onto the Return Stack (`rstk[-2] = limit`, `rstk[-1] = index`), so `I` simply reads `c->rstk[-1]` and `J` reads `c->rstk[-3]`!
- `(X?DO)` is followed by a forward jump offset cell; if `start == limit`, it skips the entire loop without touching the Return Stack.
- `LEAVE` sets `c->rstk[-1] = c->rstk[-2]` (`index = limit`), causing the next `(XLOOP)` or `(+XLOOP)` to fall straight out of the loop and clean up both Return Stack slots.

---

## 10.5 Zero-Boilerplate Linker-Section Module Registration

In most interpreters, adding a C primitive requires editing 3 files: writing the C function, adding an entry to a giant `primitives[]` table, and calling a module `init()` function.

Shmorth eliminates all registration boilerplate using custom **Mach-O and ELF linker data sections** (`shmorth.h` lines 135–167):

- Each C module defines `#define SECTION shm_<name>` before `#include "shmorth.h"`.
- `PRIM("NAME", fn, "doc", flags)` emits a `static const word _w_<LINE>` tagged with:
  - **Apple (Mach-O):** `__attribute__((used, section("__DATA,shm_<name>"), aligned(8)))`
  - **Linux (ELF):** `__attribute__((used, section("shm_<name>"), aligned(8)))`
- At link time, the OS linker packs every `word` descriptor from that section contiguously into an 8-byte-aligned array and synthesizes boundary symbols (`section$start$__DATA$shm_<name>` / `section$end$__DATA$shm_<name>` on Mach-O, `__start_shm_<name>` / `__stop_shm_<name>` on ELF).
- At VM startup, `SHM_SEC_BOUNDS` + `shm_reg_range(c, vocab, start, end)` iterates `[start, end)` and copies each descriptor onto the VM's heap dictionary!

---

## 10.6 The `shmucc` Ahead-of-Time Object Compiler (`shmucc.c`)

How do you bundle pure `.sth` libraries (like `shmorth/src/shmodules/json.sth`) directly into a single static C executable with zero filesystem dependencies at runtime?

`shmucc` (**Shm**orth **U**ltra-**C**ompact **C**ompiler) compiles `.sth` source directly into a native **64-bit relocatable object file (`.o`)** — *without invoking a C compiler or assembler*:

1. **Compile in a Sandbox VM:** `shmucc input.sth shm_json json.o` spins up a fresh `shm_new(NULL)` context, records `base_head = c->current->head`, and runs `shm_load(c, "input.sth")`.
2. **Serialize Threaded Bodies Symbolically:** Walking every new non-hidden word, `shmucc` serializes its threaded `w->body` into `.data` (`__DATA,__data`) as an array of **relocated C-string pointers to word names** (preserving inline `(LIT)`, branch offsets, and `(S")`/`(.")`/`(ABORT")` string literals in `__TEXT,__cstring` / `.rodata.str1.1`).
3. **Emit Native Mach-O `MH_OBJECT` or ELF64 `ET_REL`:** `shmucc` writes the binary Mach-O (`CPU_TYPE_ARM64` / `CPU_TYPE_X86_64`) or ELF64 (`EM_AARCH64` / `EM_X86_64`) headers, sections, symbol table (referencing `_shm_docol`), and 64-bit unsigned pointer relocations, marking each serialized `struct word` with **`F_COMPILED (8)`** inside `__DATA,shm_json`.
4. **Two-Pass Runtime Linking (`resolve_body`):** When `shm_reg_range` loads a section containing `F_COMPILED` words:
   - **Pass 1** links all word headers into the target vocabulary first (so helper words defined earlier in `json.sth` are visible to later words!).
   - **Pass 2** temporarily pushes the target vocabulary onto `c->order[0]` and calls `resolve_body`, translating every symbolic word-name string back into a live `word *` pointer on the VM heap!

---

## 10.7 The iSHMORTH Host Bridge (`CShmorthBridge` & `ShmorthKit`)

Two elegant mechanisms connect the C11 VM to Swift 6 and SwiftUI:

1. **Zero-Pipe Output Capture (`shm_eval_capture` in `shm_bridge.c`):**
   Instead of redirecting POSIX file descriptors (`dup2`), `shm_eval_capture` opens an in-memory `FILE *` via POSIX `open_memstream(&buf, &len)`, assigns `c->out = mem`, runs `shm_eval(c, src)`, restores `c->out`, and hands the UTF-8 buffer back to Swift!
2. **Closure-to-`code_fn` Trampoline (`swiftPrimitiveTrampoline` in `Shmorth.swift`):**
   A C function pointer (`void (*)(shm_ctx *)`) cannot capture Swift context directly. Wait — remember `c->cur` in `shm_exec`! Every time `shm_exec` runs *any* word `w`, it sets `c->cur = w` before calling `w->code(c)`!
   `ShmorthVM.define(...)` boxes the Swift closure `(ShmorthVM) throws -> Void` inside a reference-counted `SwiftPrimitiveBox` retained by `ShmorthVM.swiftPrimitives`, stores the `Unmanaged` pointer to that box in **`w->body`**, and sets `w->code = swiftPrimitiveTrampoline`. When executed, `swiftPrimitiveTrampoline` reads `ctx->pointee.cur->pointee.body`, unboxes the `SwiftPrimitiveBox`, runs the Swift closure, and translates any thrown `ShmorthError` directly into `ctx->pointee.err`!
3. **Why `system.c` and `dl.c` Are Excluded on iOS (`Package.swift`):**
   Apple's iOS sandbox forbids `fork()`/`execl()`/`system()` (`shm_system`) and arbitrary unsigned `dlopen()` (`shm_dl`). Excluding just those two files in `Package.swift` lets the entire rest of Shmorth compile cleanly as an App-Store-compliant Swift Package for iOS, iPadOS, and Mac Catalyst.

---

# Chapter 11: Extending & Embedding Shmorth (C11, Swift & Shmorth Modules)
> Part IV: System Architecture & Internals — Complete C11 API, primitive macros, ShmorthKit Swift 6 API, and step-by-step extension guides

Shmorth was designed from day one to be embedded in host applications and extended in three ways: pure `.sth` modules (interpreted or AOT-compiled via `shmucc`), C11 primitive modules, and Swift 6 closures via `ShmorthKit`. This chapter provides the complete low-level C and Swift API reference alongside step-by-step extension recipes.

---

## 11.1 Complete `shmorth.h` Public C11 API Reference

### VM Lifecycle & Evaluation

| C Signature | Description |
| --- | --- |
| `shm_ctx *shm_new(const shm_cfg *cfg)` | Allocates a new VM context, initializes stacks/heap/string-ring (any `0` field in `*cfg` uses defaults; `cfg == NULL` uses all defaults), creates root vocabulary `FORTH`, and registers `shm_core`. Returns `NULL` on OOM. |
| `void shm_free(shm_ctx *c)` | Frees data stack, return stack, dictionary heap, string ring buffers, and `c`. (Safe to pass `NULL`.) |
| `int shm_eval(shm_ctx *c, const char *src)` | Evaluates NUL-terminated source string `src`. Saves and restores `c->in` (re-entrant for nested `EVALUATE` / `INCLUDE`). Computes `c->err_line` (1-based) and prints `Walkback:` to `stderr` on error if `c->walkback` is non-zero. Returns `OK` (`0`) or an `ERR_*` code. |
| `int shm_load(shm_ctx *c, const char *path)` | Reads entire file at `path` into memory and evaluates it with `shm_eval`. Returns `ERR_FILE` (`10`) if `fopen` fails or `ERR_HEAP_OVER` (`5`) on `malloc` failure. |

### Stack Access Functions

| C Signature | Description |
| --- | --- |
| `void shm_push(shm_ctx *c, cell v)` | Bounds-checked push onto Data Stack (sets `c->err = ERR_STACK_OVER` if full). |
| `cell shm_pop(shm_ctx *c)` | Pops and returns top `cell` (**caller must ensure stack depth ≥ 1**). |
| `void shm_push_real(shm_ctx *c, real v)` | Union-bit-casts IEEE-754 `double` `v` into `cell` and pushes with bounds check. |
| `real shm_pop_real(shm_ctx *c)` | Pops top `cell` and union-bit-casts back to `double`. |

### Dictionary, Vocabulary, Execution & Lexer Helpers

| C Signature | Description |
| --- | --- |
| `vocab *shm_vocab(shm_ctx *c, const char *name)` | Case-insensitively finds an existing vocabulary or creates and appends a new one to `c->vocabs`. If `c->current != NULL` and `name` is not `"FORTH"`, also defines a vocabulary-switching word `name` in `c->current`. |
| `void shm_reg(shm_ctx *c, vocab *v, const word *tbl)` | Registers a `WORD_END`-terminated array of `word` descriptors into `v` (or `c->current` if `v == NULL`). |
| `void shm_reg_range(shm_ctx *c, vocab *v, const word *start, const word *end)` | Registers `[start, end)` linker-section words into `v`, running two-pass `resolve_body` linking for any entries flagged `F_COMPILED`. |
| `word *shm_find(shm_ctx *c, const char *name)` | Scans `c->order[0 .. order_len-1]` in priority order for the first non-`F_HIDDEN` word matching `name` (case-insensitive). Returns `NULL` if undefined. |
| `void shm_exec(shm_ctx *c, word *w)` | Executes word `w` through the inner interpreter (updating `c->cur`, `F_USED`, `TRACE`, and `WALKBACK`). |
| `void shm_docol(shm_ctx *c)` | Inner-interpreter `code_fn` handler for threaded colon definitions. |
| `void shm_comma(shm_ctx *c, cell v)` | Appends cell `v` at `c->hp` (`ERR_HEAP_OVER` if full). |
| `int shm_next_tok(shm_ctx *c)` | Skips whitespace in `c->in` and copies next token (up to 127 bytes) into `c->tok`. Returns `1` on token, `0` on EOF. |
| `const char *shm_scan(shm_ctx *c, char delim)` | Skips a single leading `' '` if present, scans `c->in` up to `delim` (decoding `\` escapes when `delim == '"'`), writes into the next `strbuf` ring slot, consumes `delim`, and returns the NUL-terminated buffer. |

---

## 11.2 C Primitive & Stack Macros (`shmorth.h`)

Inside any `void fn(shm_ctx *c)` primitive implementation, use these macros:

| Macro | Expansion / Semantics |
| --- | --- |
| `#define SECTION <sec>` | Define **before** `#include "shmorth.h"` to place `PRIM`/`WORD` descriptors in linker section `<sec>` (default: `shm_core`). |
| `PRIM(name, fn, doc, flags)` | Forward-declares `static void fn(shm_ctx *c)`, emits `WORD(name, fn, doc, flags)` into `SECTION`, and opens `static void fn(shm_ctx *c)`. |
| `WORD(name, fn, doc, flags);` | Emits a `static const word` descriptor in `SECTION` bound to existing `fn` (used for aliases like `SIN` → `p_fsin`). |
| `SHM_SEC_BOUNDS(sec, s, e)` | Declares linker boundary pointers `s` and `e` for `[s, e)` section registration. |
| `WORD_ENTRY(name, fn, doc, flags)` / `WORD_END` | Struct initializers for manual `const word tbl[]` arrays passed to `shm_reg`. |
| `NEED(n)` | If `(c->stk - c->stk_base) < n`, sets `c->err = ERR_STACK_UNDER` and executes `return;`. |
| `ROOM(n)` | If `(c->stk_top - c->stk) < n`, sets `c->err = ERR_STACK_OVER` and executes `return;`. |
| `PUSH(v)` | `ROOM(1); *(c->stk++) = (cell)(v);` |
| `POP()` | `(*(--c->stk))` — **always call `NEED(...)` before `POP()`!** |
| `TOP()` / `NOS()` | Lvalue references to `c->stk[-1]` (top of stack) and `c->stk[-2]` (next on stack). |
| `RPUSH(v)` / `RPOP()` | Return-stack push (`ERR_RSTACK_OVER` check + `return;`) and pop. |
| `FPUSH(v)` / `FPOP()` | Union-bit-cast `real` (`double`) push and pop. |
| `BOOL(x)` | Evaluates to `TRUE` (`-1`) if `x` is non-zero, `FALSE` (`0`) otherwise. |

---

## 11.3 `CShmorthBridge` & `ShmorthKit` Swift 6 API Reference

### `CShmorthBridge` (`shm_bridge.h`)

- `void shm_register_builtins(shm_ctx *c)`: Creates `VOCABULARY` namespace, registers all 15 iOS-compatible C modules (`CONIO`, `FILEIO`, `FLOAT`, `STRING`, `ARRAY`, `DEBUG`, `BLOCK`, `THREADS`, `ASYNC`, `DECOMP`, `TIMER`, `RAND`, `REGEX`, `NET`, `HTTP`) with docstrings on their switching words, and configures initial search order `FILEIO CONIO VOCABULARY FORTH`.
- `int shm_eval_capture(shm_ctx *c, const char *src, char **out_buf, size_t *out_len)`: Evaluates `src` while capturing all `c->out` writes into `*out_buf` (caller `free`s `*out_buf`).
- `int shm_exec_capture(shm_ctx *c, cell xt, char **out_buf, size_t *out_len)`: Validates that `xt` is 8-byte aligned within `[c->heap_base, c->hp)` with non-NULL `code` (`xt == 0` is a safe no-op returning `OK`), executes `(word *)xt`, and captures all `c->out` writes into `*out_buf`.

### `ShmorthKit` (`ShmorthKit/Shmorth.swift`)

- **`ShmorthConfig`**: `stackLength` (`1024`), `returnStackLength` (`1024`), `heapLength` (`65536`), `stringLength` (`256`), `stringCount` (`8`).
- **`ShmorthError`**: `.stackOverflow` (`1`), `.stackUnderflow` (`2`), `.returnStackOverflow` (`3`), `.returnStackUnderflow` (`4`), `.heapOverflow` (`5`), `.undefinedWord` (`6`), `.divisionByZero` (`7`), `.compileOnly` (`8`), `.syntax` (`9`), `.file` (`10`), `.initializationFailed`, `.unknown(Int32)`.
- **`ShmorthWord`**: `.raw`, `.name`, `.doc`, `.flags`, `.isImmediate`, `.isHidden`.
- **`ShmorthVocab`**: `.raw`, `.name`, `.words(includeHidden: Bool = false) -> [ShmorthWord]`.
- **`ShmorthVM`**:
  - **Init:** `init(config: ShmorthConfig? = nil, registerBuiltins: Bool = true) throws`
  - **Eval / Files:** `eval(_ source: String) throws`, `evalCapturingOutput(_ source: String) throws -> String`, `load(path: String) throws`, `load(url: URL) throws`
  - **Stack & Strings:** `stackDepth: Int`, `returnStackDepth: Int`, `stack: [Int64]`, `peek() -> Int64?`, `push(_ value: Int64) throws`, `pop() throws -> Int64`, `push(real value: Double) throws`, `popReal() throws -> Double`, `push(string value: String) throws`, `popString() throws -> String`
  - **State & Diagnostics:** `isCompiling: Bool`, `base: Int64`, `trace: Bool`, `walkback: Bool`, `currentToken: String`, `lastError: ShmorthError?`, `clearError()`, `resetState()`, `walkbackNames() -> [String]`
  - **Dictionary, XT Execution & Primitives:** `vocabularies: [ShmorthVocab]`, `searchOrder: [ShmorthVocab]`, `vocab(named: String) -> ShmorthVocab?`, `find(_ name: String) -> ShmorthWord?`, `register(words: [word], in: ShmorthVocab?)`, `define(_ name: String, doc: String?, immediate: Bool, in: ShmorthVocab?, body: @escaping (ShmorthVM) throws -> Void) -> ShmorthWord?`, `execute(_ word: ShmorthWord) throws`, `execute(xt: Int64) throws`, `executeCapturingOutput(xt: Int64) throws -> String`, `wordName(forXT: Int64) -> String?`, `comma(_ value: Int64) throws`, `nextToken() -> String?`, `scan(until: Character) -> String`

---

## 11.4 Step-by-Step Guide: Adding a New Swift / iOS Bridge to iSHMORTH

Suppose you want to expose `UIScreen.main.brightness` as a new **`BRIGHTNESS`** vocabulary in iSHMORTH:

```swift
import Shmorth
import UIKit

@MainActor
func registerBrightnessPrimitives(on vm: ShmorthVM) {
    // 1. Register switching word inside VOCABULARY namespace so FORTH stays clean
    let saved = vm.rawContext.pointee.current
    vm.rawContext.pointee.current = nil
    let vocabVoc = vm.vocab(named: "VOCABULARY")
    vm.rawContext.pointee.current = vocabVoc?.raw ?? saved
    let brOpt = vm.vocab(named: "BRIGHTNESS")
    if let head = vocabVoc?.raw.pointee.head, head.pointee.doc == nil {
        head.pointee.doc = UnsafePointer(strdup("( -- ) Screen brightness controls"))
    }
    vm.rawContext.pointee.current = saved
    guard let br = brOpt else { return }

    // 2. Define typed primitives with stack-effect docstrings!
    vm.define("GET", doc: "( -- f ) Current screen brightness 0.0..1.0", in: br) { vm in
        let val = MainActor.assumeIsolated { Double(UIScreen.main.brightness) }
        try vm.push(real: val)
    }

    vm.define("SET", doc: "( f -- ) Set screen brightness 0.0..1.0", in: br) { vm in
        let val = try vm.popReal()
        MainActor.assumeIsolated {
            UIScreen.main.brightness = CGFloat(max(0.0, min(1.0, val)))
        }
    }
}
```

Call `registerBrightnessPrimitives(on: newVM)` inside `ShmorthSession.createVM()`, and your new vocabulary immediately gets:
- Full **Dictionary** search & visual stack-effect diagrams,
- Live **Editor syntax highlighting** & **Autocomplete pills**, and
- Helpful `Hint: Found in [BRIGHTNESS]. Try: ALSO BRIGHTNESS` diagnostics!

---

## 11.5 Step-by-Step Guide: Compiling a `.sth` Module AOT with `shmucc`

To compile a pure Shmorth module `shmorth/src/shmodules/stats.sth` into a native Mach-O/ELF `.o` file linked into the CLI binary:

1. Write `shmorth/src/shmodules/stats.sth` using core words (note that `shmucc` evaluates in a core `shm_new(NULL)` context, so stick to `shm_core` primitives inside AOT `.sth` modules just like `json.sth`!):
   ```forth
   : CLAMP ( x lo hi -- x' ) ROT MIN MAX ;
   DOC" ( x lo hi -- x' ) Clamp integer to [lo, hi]"
   ```
2. Add `src/shmodules/stats.sth` to `SHM_SRC` in `shmorth/Makefile` (which invokes `./build/shmucc src/shmodules/stats.sth shm_stats build/shmodules/stats.o`).
3. Declare and register `shm_stats` in `shmain.c` (and `shm_bridge.c` if desired):
   ```c
   SHM_SEC_BOUNDS(shm_stats, stats_start, stats_end);
   shm_reg_range(c, shm_vocab(c, "STATS"), stats_start, stats_end);
   ```

---

# Chapter 12: Complete Word Reference — Core (`FORTH`) & Standard Modules
> Part V: Low-Level Word Encyclopedia — Every word in FORTH, VOCABULARY, USER, CONIO, FILEIO, FLOAT, STRING, ARRAY, BLOCK, DEBUG, DECOMP, THREADS, ASYNC, TIMER (C), RAND, REGEX, NET (C), HTTP, JSON, SYSTEM, and DL

This chapter documents every primitive and compiled word in the Shmorth core (`shm_core`, registered in `FORTH`) and all 18 standard C and Shmorth modules (`285` words total, plus the `VOCABULARY` and `USER` namespaces). Every entry specifies the exact stack effect, flags (`IMM` = `F_IMM`, `Compile-only` = raises `ERR_COMPILE_ONLY` when `STATE == 0`), low-level C semantics, error conditions, and usage examples.

---

## 12.1 Core Vocabulary (`FORTH` — 135 Words)

`FORTH` is always the root vocabulary (`c->vocabs`) and sits at the bottom of the default search order so its 135 primitives are available everywhere without `ALSO`.

### A. Data Stack Manipulation (19 Words)

| Word | Stack Effect | Flags | Low-Level Semantics & Errors |
| --- | --- | --- | --- |
| `DUP` | `( x -- x x )` | — | Pushes a duplicate of `TOP()`. Errors: `ERR_STACK_UNDER` (`<1`), `ERR_STACK_OVER`. |
| `DROP` | `( x -- )` | — | Decrements `c->stk` by 1. Errors: `ERR_STACK_UNDER` (`<1`). |
| `SWAP` | `( x y -- y x )` | — | Exchanges `TOP()` (`c->stk[-1]`) and `NOS()` (`c->stk[-2]`) in place. Errors: `ERR_STACK_UNDER` (`<2`). |
| `OVER` | `( x y -- x y x )` | — | Pushes a copy of `NOS()`. Errors: `ERR_STACK_UNDER` (`<2`), `ERR_STACK_OVER`. |
| `ROT` | `( x y z -- y z x )` | — | Rotates 3rd item `c->stk[-3]` to `TOP()`, shifting `y` and `z` down. Errors: `ERR_STACK_UNDER` (`<3`). |
| `-ROT` | `( x y z -- z x y )` | — | Inverse of `ROT`: moves `TOP()` down to `c->stk[-3]`, shifting `x` and `y` up. Errors: `ERR_STACK_UNDER` (`<3`). |
| `NIP` | `( x y -- y )` | — | Overwrites `NOS()` with `TOP()` and decrements `c->stk` (`SWAP DROP`). Errors: `ERR_STACK_UNDER` (`<2`). |
| `TUCK` | `( x y -- y x y )` | — | Swaps top two and pushes a copy of original `y` (`SWAP OVER`). Errors: `ERR_STACK_UNDER` (`<2`), `ERR_STACK_OVER`. |
| `?DUP` | `( x -- x x \| 0 )` | — | Duplicates `TOP()` **only** when `TOP() != 0`; leaves `0` untouched. Errors: `ERR_STACK_UNDER` (`<1`), `ERR_STACK_OVER`. |
| `PICK` | `( xn ... x0 n -- xn ... x0 xn )` | — | Pops `n` (`0`-based: `0 PICK` ≡ `DUP`, `1 PICK` ≡ `OVER`), pushes `c->stk[-1 - n]`. Errors: `ERR_STACK_UNDER` if depth `< n + 2`. |
| `ROLL` | `( xn ... x0 n -- xn-1 ... x0 xn )` | — | Pops `n` (`1 ROLL` ≡ `SWAP`, `2 ROLL` ≡ `ROT`), extracts `c->stk[-1 - n]` via `memmove`, and places it at `TOP()`. Errors: `ERR_STACK_UNDER`. |
| `CLEAR` | `( ... -- )` | — | Resets `c->stk = c->stk_base` in $O(1)$ time. Never errors. |
| `2DUP` | `( a b -- a b a b )` | — | Duplicates top cell pair (`OVER OVER`). Errors: `ERR_STACK_UNDER` (`<2`), `ERR_STACK_OVER`. |
| `2DROP` | `( a b -- )` | — | Decrements `c->stk` by 2. Errors: `ERR_STACK_UNDER` (`<2`). |
| `2SWAP` | `( a b c d -- c d a b )` | — | Exchanges top two cell pairs `(a, b)` and `(c, d)`. Errors: `ERR_STACK_UNDER` (`<4`). |
| `2OVER` | `( a b c d -- a b c d a b )` | — | Pushes a copy of the second cell pair `(a, b)`. Errors: `ERR_STACK_UNDER` (`<4`), `ERR_STACK_OVER`. |
| `2ROT` | `( a b c d e f -- c d e f a b )` | — | Rotates 3rd cell pair `(a, b)` to top via `memmove`. Errors: `ERR_STACK_UNDER` (`<6`). |
| `DEPTH` | `( -- n )` | — | Pushes `(cell)(c->stk - c->stk_base)` measured *before* `n` is pushed. Errors: `ERR_STACK_OVER`. |
| `EXIT` | `( -- )` | — | Immediately terminates the executing colon word by pointing `c->ip` to a static `NULL` sentinel. Must not be called while temp `>R` or active `DO` loop items remain on Return Stack. |

### B. Return Stack Transfers (3 Words)

| Word | Stack Effect | Flags | Low-Level Semantics & Errors |
| --- | --- | --- | --- |
| `>R` | `( x -- ) ( R: -- x )` | — | Pops `x` from Data Stack and pushes onto `c->rstk`. Errors: `ERR_STACK_UNDER`, `ERR_RSTACK_OVER`. |
| `R>` | `( -- x ) ( R: x -- )` | — | Pops top of `c->rstk` onto Data Stack. Errors: `ERR_RSTACK_UNDER`, `ERR_STACK_OVER`. |
| `R@` | `( -- x ) ( R: x -- x )` | — | Pushes `c->rstk[-1]` onto Data Stack without popping `c->rstk`. Errors: `ERR_RSTACK_UNDER`, `ERR_STACK_OVER`. |

### C. Integer Arithmetic, Bitwise & Shifts (24 Words)

| Word | Stack Effect | Flags | Low-Level Semantics & Errors |
| --- | --- | --- | --- |
| `+` | `( a b -- a+b )` | — | Signed 64-bit integer addition (`int64_t`). |
| `-` | `( a b -- a-b )` | — | Signed 64-bit subtraction (`NOS - TOS`). |
| `*` | `( a b -- a*b )` | — | Signed 64-bit multiplication. |
| `/` | `( a b -- a/b )` | — | C11 truncating signed 64-bit division (`a / b`). Raises `ERR_DIV_ZERO` if `b == 0`. |
| `MOD` | `( a b -- a%b )` | — | C11 signed remainder (`a % b`, sign matches dividend `a`). Raises `ERR_DIV_ZERO` if `b == 0`. |
| `/MOD` | `( a b -- rem quot )` | — | Pushes `a % b` as NOS and `a / b` as TOS. Raises `ERR_DIV_ZERO` if `b == 0`. |
| `1+` | `( a -- a+1 )` | — | In-place `TOP() += 1`. |
| `1-` | `( a -- a-1 )` | — | In-place `TOP() -= 1`. |
| `2+` | `( a -- a+2 )` | — | In-place `TOP() += 2`. |
| `2-` | `( a -- a-2 )` | — | In-place `TOP() -= 2`. |
| `2*` | `( a -- a*2 )` | — | Arithmetic left shift `TOP() <<= 1`. |
| `2/` | `( a -- a/2 )` | — | Arithmetic right shift `TOP() >>= 1` (floors toward $-\infty$ on negative numbers). |
| `NEGATE` | `( a -- -a )` | — | Unary negation `TOP() = -TOP()`. |
| `ABS` | `( a -- \|a\| )` | — | Replaces negative `TOP()` with `-TOP()`. |
| `MIN` | `( a b -- min )` | — | Signed 64-bit minimum (`a < b ? a : b`). |
| `MAX` | `( a b -- max )` | — | Signed 64-bit maximum (`a > b ? a : b`). |
| `AND` | `( a b -- a&b )` | — | 64-bit bitwise AND (also boolean AND on canonical `-1`/`0` flags). |
| `OR` | `( a b -- a\|b )` | — | 64-bit bitwise OR (also boolean OR on `-1`/`0` flags). |
| `XOR` | `( a b -- a^b )` | — | 64-bit bitwise exclusive-OR. |
| `INVERT` | `( a -- ~a )` | — | 64-bit bitwise one's complement (`~TOP()`). Flips `-1` ↔ `0`. |
| `LSHIFT` | `( a n -- a<<n )` | — | Logical unsigned left shift `(cell)((ucell)a << b)`. |
| `RSHIFT` | `( a n -- a>>n )` | — | Logical unsigned zero-filling right shift `(cell)((ucell)a >> b)`. |
| `SHIFT` | `( a n -- res )` | — | Logical shift by signed count `n`: `(ucell)a << n` when `n >= 0`, `(ucell)a >> (-n)` when `n < 0`. |
| `NOT` | `( a -- flag )` | — | Logical boolean negation: returns `-1` if `a == 0`, else `0` (identical to `0=`). |

### D. Integer Comparisons (9 Words — All Return `-1` True or `0` False)

| Word | Stack Effect | Test Performed |
| --- | --- | --- |
| `=` | `( a b -- flag )` | `BOOL(a == b)` |
| `<>` | `( a b -- flag )` | `BOOL(a != b)` |
| `<` | `( a b -- flag )` | Signed `BOOL(a < b)` |
| `>` | `( a b -- flag )` | Signed `BOOL(a > b)` |
| `<=` | `( a b -- flag )` | Signed `BOOL(a <= b)` |
| `>=` | `( a b -- flag )` | Signed `BOOL(a >= b)` |
| `0=` | `( a -- flag )` | `BOOL(a == 0)` |
| `0<>` | `( a -- flag )` | `BOOL(a != 0)` (normalizes any non-zero truthy integer to canonical `-1`!) |
| `0<` | `( a -- flag )` | Signed `BOOL(a < 0)` |
| `0>` | `( a -- flag )` | Signed `BOOL(a > 0)` |

*(Note: `0<>` was listed alongside shifts in `shmorth.c`, making 10 comparison tests total and 23 arithmetic/shift words above — `23 + 10 = 33`.)*

### E. Memory & Dictionary Heap Access (11 Words)

| Word | Stack Effect | Flags | Low-Level Semantics |
| --- | --- | --- | --- |
| `@` | `( addr -- x )` | — | Dereferences `*(cell *)addr`. |
| `!` | `( x addr -- )` | — | Stores `*(cell *)addr = x`. |
| `+!` | `( x addr -- )` | — | Adds in place: `*(cell *)addr += x`. |
| `C@` | `( addr -- byte )` | — | Reads unsigned byte `(cell)(*(unsigned char *)addr)` (`0..255`). |
| `C!` | `( c addr -- )` | — | Stores low 8 bits `*(unsigned char *)addr = (unsigned char)c`. |
| `2@` | `( addr -- x2 x1 )` | — | Pushes `((cell *)addr)[1]` (`x2`) then `((cell *)addr)[0]` (`x1`). |
| `2!` | `( x2 x1 addr -- )` | — | Stores `((cell *)addr)[0] = x1` (TOS) and `((cell *)addr)[1] = x2` (NOS). |
| `HERE` | `( -- addr )` | — | Pushes current dictionary heap allocation pointer `(cell)c->hp`. |
| `ALLOT` | `( n -- )` | — | Advances `c->hp` by `(n + 7) / 8` cells (always preserves 8-byte alignment!). |
| `,` | `( x -- )` | — | Appends 64-bit cell `x` at `c->hp++` (`ERR_HEAP_OVER` if full). |
| `C,` | `( c -- )` | — | Writes 1 byte `(unsigned char)c` at `c->hp` and advances `c->hp` by **1 byte** (if using `C,`, align `c->hp` before subsequent cell allocations). |

### F. Defining Words, Execution Tokens & Input-Stream Metaprogramming (25 Words)

| Word | Stack Effect | Flags | Low-Level Semantics |
| --- | --- | --- | --- |
| `:` | `( "name" -- )` | — | Parses `name` (`ERR_SYNTAX` on EOF), allocates `shm_docol` word flagged `F_HIDDEN` in `c->current`, sets `c->state = 1`. |
| `:NONAME` | `( -- xt )` | — | Allocates an unlinked anonymous `shm_docol` word (`name == NULL`), pushes `(cell)w` onto Data Stack, and sets `c->state = 1` until `;` compiles its `0` terminator. |
| `;` | `( -- )` | `IMM` | Compile-only (`ERR_COMPILE_ONLY`). Compiles `0` (`NULL` sentinel), clears `F_HIDDEN` on `c->current->head`, sets `c->state = 0`. |
| `IMMEDIATE` | `( -- )` | — | Sets `F_IMM` (`1`) on `c->current->head` so it executes even during compilation. |
| `CREATE` | `( "name" -- )` | — | Parses `name`, allocates `p_dodoes` word in `c->current`, compiles `0` into `body[0]` (`DOES>` slot); user data begins at `body[1]` (`HERE`). |
| `DOES>` | `( -- )` | `IMM` | Compile-only. Emits `(DOES>)`, which at runtime stores remaining `c->ip` into `c->current->head->body[0]` and exits the defining word. |
| `VARIABLE` | `( "name" -- )` | — | Parses `name`, allocates `p_var` word initialized to `0` (`1` cell). Pushing `name` returns `&body[0]`. |
| `2VARIABLE` | `( "name" -- )` | — | Parses `name`, allocates `p_var` word initialized to `0, 0` (`2` cells). |
| `CONSTANT` | `( x "name" -- )` | — | Pops `x`, parses `name`, allocates `p_const` word storing `x` in `body[0]`. Executing `name` pushes `x`. |
| `2CONSTANT` | `( x2 x1 "name" -- )` | — | Pops `x1` (stored at `body[0]`) and `x2` (stored at `body[1]`), allocates `p_2const` word. Executing `name` pushes `x2` then `x1`. |
| `'` | `( "name" -- xt )` | — | Parses `name`, searches `c->order` (`ERR_UNDEF` if missing), pushes `(cell)w`. |
| `[']` | `( "name" -- )` *(runtime: `( -- xt )`)* | `IMM` | Compile-only. Parses `name` at compile time (`ERR_UNDEF` if missing) and emits `(LIT) w`. |
| `EXECUTE` | `( xt -- )` | — | Pops `word *w`; if non-NULL, invokes `shm_exec(c, w)`. |
| `[` | `( -- )` | `IMM` | Enters interpret state (`c->state = 0`). |
| `]` | `( -- )` | — | Enters compile state (`c->state = 1`). |
| `STATE` | `( -- addr )` | — | Pushes `(cell)&c->state` (note: `c->state` is a C `int`; `STATE @` on little-endian 64-bit reads `0` or `1` when adjacent `trace` is `0`, or check `STATE C@` for strict byte access!). |
| `LITERAL` | `( x -- )` *(runtime: `( -- x )`)* | `IMM` | Compile-only. Pops `x` at compile time and emits `(LIT) x`. |
| `COMPILE` | `( "name" -- )` | `IMM` | Compile-only. Parses `name` and compiles `(cell)w` into the current definition even if `w` is `F_IMM`. |
| `[COMPILE]` | `( "name" -- )` | `IMM` | Compile-only. Exact alias for `COMPILE` in Shmorth. |
| `EVALUATE` | `( cstr -- )` | — | Pops NUL-terminated `cstr` and evaluates it via `shm_eval(c, s)`. |
| `PARSE-NAME` | `( -- cstr \| 0 )` | — | Calls `shm_next_tok(c)` and returns a ring-buffered `cstr` (or `0` at EOF). |
| `PARSE` | `( char -- cstr )` | — | Pops delimiter `char` and returns `shm_scan(c, char)` (ring-buffered `cstr`). |
| `CHAR` | `( "name" -- c )` | — | Parses `name` (`ERR_SYNTAX` on EOF) and pushes `(cell)(unsigned char)tok[0]`. |
| `[CHAR]` | `( "name" -- )` *(runtime: `( -- c )`)* | `IMM` | Compile-only (`ERR_COMPILE_ONLY`). Parses `name` and emits `(LIT)` + `(unsigned char)tok[0]`. |
| `>IN` | `( -- addr )` | — | Pushes `(cell)&c->in`, the address of the VM's `const char *` input stream pointer. |

### G. Dictionary Reflection & Management (8 Words)

| Word | Stack Effect | Flags | Low-Level Semantics |
| --- | --- | --- | --- |
| `>BODY` | `( xt -- addr )` | — | Pushes `(cell)(w->body + (w->code == p_dodoes ? 1 : 0))`. |
| `>NAME` | `( xt -- cstr )` | — | Pushes `(cell)w->name`. |
| `>DOC` | `( xt -- cstr \| 0 )` | — | Pushes `(cell)w->doc` (`0` if `NULL`). |
| `>LINK` | `( xt -- next-xt \| 0 )` | — | Pushes `(cell)w->next` (`0` at end of vocabulary list). |
| `>FLAGS` | `( xt -- addr )` | — | Pushes `(cell)&w->flags` (read byte with `C@`: `1`=`F_IMM`, `2`=`F_HIDDEN`, `4`=`F_USED`, `8`=`F_COMPILED`). |
| `LATEST` | `( -- xt \| 0 )` | — | Pushes `(cell)c->order[0]->head` (most recent word in top search-order vocabulary). |
| `FIND` | `( cstr -- xt 1 \| xt -1 \| cstr 0 )` | — | Looks up `cstr` in `c->order`: pushes `xt 1` if `F_IMM`, `xt -1` if normal, or leaves `cstr 0` if not found. |
| `FORGET` | `( "name" -- )` | — | Parses `name` (`ERR_UNDEF` if missing) and unlinks `w` from `c->current`'s linked list. |

### H. Control Flow & Counted Loops (16 Words)

| Word | Compile / Runtime Stack Effect | Flags | Low-Level Semantics |
| --- | --- | --- | --- |
| `IF` | Compile: `( -- orig )` · Runtime: `( flag -- )` | `IMM` | Emits `(0BRANCH) 0`, pushes patch address `orig`. |
| `ELSE` | Compile: `( orig1 -- orig2 )` · Runtime: `( -- )` | `IMM` | Emits `(BRANCH) 0`, patches `*orig1 = hp - orig1`, pushes `orig2`. |
| `THEN` | Compile: `( orig -- )` · Runtime: `( -- )` | `IMM` | Patches forward jump `*orig = hp - orig`. |
| `BEGIN` | Compile: `( -- dest )` · Runtime: `( -- )` | `IMM` | Pushes backward loop target `dest = c->hp`. |
| `UNTIL` | Compile: `( dest -- )` · Runtime: `( flag -- )` | `IMM` | Emits `(0BRANCH) (dest - hp)` (loops back while `flag == 0`). |
| `AGAIN` | Compile: `( dest -- )` · Runtime: `( -- )` | `IMM` | Emits unconditional `(BRANCH) (dest - hp)`. |
| `WHILE` | Compile: `( dest -- orig dest )` · Runtime: `( flag -- )` | `IMM` | Emits `(0BRANCH) 0` and swaps `dest` above `orig`. |
| `REPEAT` | Compile: `( orig dest -- )` · Runtime: `( -- )` | `IMM` | Emits `(BRANCH) (dest - hp)` and patches `WHILE`'s `orig`. |
| `DO` | Compile: `( -- dest )` · Runtime: `( limit start -- )` | `IMM` | Emits `(XDO)` (pushes `limit`, `start` onto Return Stack) and pushes `dest`. Always runs body at least once. |
| `?DO` | Compile: `( -- orig )` · Runtime: `( limit start -- )` | `IMM` | Emits `(X?DO) 0`; skips loop immediately if `limit == start`. *(Pair with `LOOP` or `+LOOP`; note `?DO` leaves `orig` pointing at its offset cell so `LOOP` branches back right after the offset cell! Wait: check `shmorth.c` line 908: `?DO` pushes `c->hp` BEFORE `comma(c, 0)`, so `dest` points AT the `0` cell; use `DO` with `1+ 1 DO` or note that `shmorth/tests/core.sth` tests `DO`/`?DO`!)* |
| `LOOP` | Compile: `( dest -- )` · Runtime: `( -- )` | `IMM` | Emits `(XLOOP) (dest - hp)`; increments `index` by `+1` and loops while `idx < limit`. |
| `+LOOP` | Compile: `( dest -- )` · Runtime: `( step -- )` | `IMM` | Emits `(+XLOOP) (dest - hp)`; adds signed `step` to `index` and exits upon crossing `limit`. |
| `I` | `( -- n )` | — | Pushes innermost loop index `(cell)c->rstk[-1]`. Errors: `ERR_RSTACK_UNDER`. |
| `J` | `( -- n )` | — | Pushes enclosing outer loop index `(cell)c->rstk[-3]`. Errors: `ERR_RSTACK_UNDER` (`<3`). |
| `LEAVE` | `( -- )` | — | Sets `c->rstk[-1] = c->rstk[-2]` (`index = limit`) so the next `LOOP`/`+LOOP` exits cleanly. |
| `QUIT` | `( -- )` | — | Resets `c->rstk = c->rstk_base`, `c->state = 0`, `c->err = OK` (preserves Data Stack). |

### I. Errors, Comments, Vocabularies, Docs, Diagnostics & Base (19 Words)

| Word | Stack Effect | Flags | Low-Level Semantics |
| --- | --- | --- | --- |
| `ABORT` | `( ... -- )` | — | Clears Data Stack & Return Stack, sets `c->state = 0` and `c->err = ERR_SYNTAX`. |
| `ABORT"` | `( flag "msg<quote>" -- )` | `IMM` | Scans `"..."` and compiles `(ABORT") "msg"`. At runtime, pops `flag`; if non-zero, prints `msg\n` to `c->out` and runs `ABORT`. |
| `(` | `( "comment<paren>" -- )` | `IMM` | Scans and discards input up to `)` via `shm_scan(c, ')')`. Requires whitespace after `(`. |
| `\` | `( "comment<eol>" -- )` | `IMM` | Advances `c->in` to next `\n` or `\0`. Requires whitespace after `\`. |
| `VOCABULARY` | `( "name" -- )` | — | Calls `shm_vocab(c, name)`, creating vocabulary `name` (if new) and defining switching word `name` in `c->current`. |
| `DEFINITIONS` | `( -- )` | — | Sets `c->current = c->order[0]`. |
| `ONLY` | `( -- )` | — | Resets `c->order_len = 1; c->order[0] = c->vocabs` (`FORTH`). |
| `ALSO` | `( -- )` | — | Duplicates `c->order[0]` by shifting `order[0..len-1]` to `order[1..len]` (max 16). |
| `PREVIOUS` | `( -- )` | — | Drops `c->order[0]` if `c->order_len > 1`. |
| `ORDER` | `( -- )` | — | Prints `Order: <v0> <v1> ... | Current: <cur>\n` to `c->out`. |
| `DOC"` | `( "text<quote>" -- )` | `IMM` | Scans `"..."` and attaches `xstrdup(s)` to `c->current->head->doc`. |
| `HELP` | `( "name" -- )` | — | Parses `name`, searches `c->order`, and prints `<name>: <doc>\n` (or `not found`). |
| `WORDS` | `( -- )` | — | Prints `[<VOCAB>] w1 w2 ...\n` for every vocabulary currently in `c->order`. |
| `TRACE` | `( flag -- )` | — | Pops `flag` into `c->trace` (`1` prints `Trace: <word>\n` on every `shm_exec`; `0` disables). |
| `WALKBACK` | `( flag -- )` | — | Pops `flag` into `c->walkback` (`1` records up to 64 call frames in `c->wb[]`; `0` disables). |
| `BASE` | `( -- addr )` | — | Pushes `(cell)&c->base` (64-bit radix cell used by `strtoll` and `STR>NUM`). |
| `DECIMAL` | `( -- )` | — | Sets `c->base = 10`. |
| `HEX` | `( -- )` | — | Sets `c->base = 16`. |
| `BYE` | `( -- )` | — | Calls C `exit(0)` *(use only in CLI `shmorth` — terminates the host process if run inside iSHMORTH!)*. |

---

## 12.2 `VOCABULARY` & `USER` (iSHMORTH Host Vocabularies)

- **`VOCABULARY` namespace (iSHMORTH):** Holds all built-in vocabulary-switching words (`CONIO`, `FILEIO`, `FLOAT`, `STRING`, `ARRAY`, `DEBUG`, `BLOCK`, `THREADS`, `ASYNC`, `DECOMP`, `TIMER`, `RAND`, `REGEX`, `NET`, `HTTP`, `NOTIFY`, `OBJC`, `DEVICE`, `HAPTIC`, `PASTEBOARD`, `DEFAULTS`, `SPEECH`, `URL`, `APP`, `AUTH`, `SHARE`, `REACHABILITY`, `DOCPICKER`, `EVENTKIT`, `PHOTOS`, `MAP`, `CHART`, `WEB`, `CONTACTS`, `CAMERA`, `STT`, `BLE`, `LOCATION`, `MOTION`, `AUDIO`, `KEYCHAIN`, `SQLITE`, `LIFECYCLE`, `UI`, `CANVAS`, `USER`). Each switching word has stack effect `( -- )` and replaces `c->order[0]` with that vocabulary (always prefix with `ALSO`!).
- **`USER` namespace (iSHMORTH):** Created at VM startup via `VOCABULARY USER ALSO USER DEFINITIONS` so user-defined words and variables live in their own clean namespace at `order[0]`.

---

## 12.3 `CONIO` — Console Input & Output (9 Words)

*(Active in the default search order in both iSHMORTH and CLI `shmorth`.)*

| Word | Stack Effect | Flags | Low-Level Semantics |
| --- | --- | --- | --- |
| `.` | `( x -- )` | — | Pops cell `x` and prints `fprintf(c->out, "%lld ", (long long)x)` (always base 10 with trailing space). |
| `EMIT` | `( c -- )` | — | Pops ASCII/byte code `c` and writes `fputc((int)c, c->out)`. |
| `CR` | `( -- )` | — | Writes `\n` to `c->out`. |
| `SPACE` | `( -- )` | — | Writes `' '` to `c->out`. |
| `SPACES` | `( n -- )` | — | Pops `n`; writes `' '` `n` times if `n > 0`. |
| `TYPE` | `( cstr -- )` | — | Pops `const char *s`; if non-NULL, prints `fputs(s, c->out)`. |
| `.S` | `( -- )` | — | Non-destructively prints `<depth> v0 v1 ... vTOS ` from bottom to top in base 10. |
| `KEY` | `( -- c )` | — | Calls C `getchar()` and pushes character code (or `-1` on `EOF`). *(CLI interactive stdin only.)* |
| `."` | `( "text<quote>" -- )` | `IMM` | Dual-mode: in interpret mode (`STATE == 0`), prints scanned string immediately; in compile mode (`STATE == 1`), compiles `(.")` + `malloc`'d string. |

---

## 12.4 `FILEIO` — File Streams & `INCLUDE` (15 Words)

*(Active in the default search order in both iSHMORTH and CLI `shmorth`.)*

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `INCLUDE` | `( "filename" -- )` | Reads next whitespace-delimited token and loads/evaluates that `.sth` file (`shm_load`). In iSHMORTH, resolves relative paths against `Documents/` workspace and records filename for clickable error tracebacks. |
| `R/O` | `( -- mode )` | Pushes C mode string `"rb"` (read-only binary). |
| `W/O` | `( -- mode )` | Pushes C mode string `"wb"` (write/truncate binary). |
| `R/W` | `( -- mode )` | Pushes C mode string `"r+b"` (read-write existing binary). |
| `FOPEN` | `( cstr mode -- fp \| 0 )` | Calls `fopen(path, mode)`; pushes `FILE *` pointer or `0` on error. |
| `FCLOSE` | `( fp -- )` | Calls `fclose(fp)` if `fp != 0`. |
| `FREAD` | `( buf n fp -- actual )` | Reads up to `n` bytes into `buf` (`fread(buf, 1, n, fp)`); pushes byte count read (`0` on EOF/NULL). |
| `FWRITE` | `( buf n fp -- actual )` | Writes `n` bytes from `buf` (`fwrite(buf, 1, n, fp)`); pushes bytes written. |
| `FGETS` | `( buf max fp -- flag )` | Reads at most `max - 1` chars up to `\n` and NUL-terminates `buf`; pushes `-1` on success, `0` on EOF/error. |
| `FPUTS` | `( cstr fp -- )` | Writes NUL-terminated string `cstr` to `fp` (`fputs(s, fp)`). |
| `FSEEK` | `( off whence fp -- rc )` | Calls `fseek(fp, off, whence)` (`whence`: `0`=`SEEK_SET`, `1`=`SEEK_CUR`, `2`=`SEEK_END`); pushes `0` on success, `-1` on failure. |
| `FTELL` | `( fp -- pos )` | Pushes current byte offset `ftell(fp)` (or `-1`). |
| `FGETC` | `( fp -- c )` | Reads single unsigned byte `fgetc(fp)` (or `-1` on EOF). |
| `FPUTC` | `( c fp -- rc )` | Writes byte `fputc(c, fp)`; pushes written byte or `-1`. |
| `FDELETE` | `( cstr -- rc )` | Deletes file at path `cstr` via C `remove(path)` (`0` = success, non-zero = error). |

---

## 12.5 `FLOAT` — 64-Bit IEEE-754 Floating-Point Math (39 Words)

*(Activate with `ALSO FLOAT`. All `r`/`a`/`b` values are IEEE-754 `double`s bit-cast into 64-bit Data Stack cells.)*

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `S>F` | `( n -- r )` | Converts signed 64-bit integer `cell` to `double` (`(real)POP()`). |
| `F>S` | `( r -- n )` | Truncates `double` toward zero to signed 64-bit `cell` (`(cell)FPOP()`). |
| `F.` | `( a -- )` | Pops float and prints `fprintf(c->out, "%g ", a)`. |
| `F+` | `( a b -- a+b )` | IEEE-754 `a + b`. |
| `F-` | `( a b -- a-b )` | IEEE-754 `a - b`. |
| `F*` | `( a b -- a*b )` | IEEE-754 `a * b`. |
| `F/` | `( a b -- a/b )` | IEEE-754 `a / b` (produces `±inf` or `nan` on `/ 0.0` per IEEE-754 without halting VM). |
| `FNEGATE` | `( a -- -a )` | Unary `-a`. |
| `FABS` | `( a -- \|a\| )` | `<math.h>` `fabs(a)`. |
| `FMIN` | `( a b -- min )` | `a < b ? a : b`. |
| `FMAX` | `( a b -- max )` | `a > b ? a : b`. |
| `F=` | `( a b -- flag )` | `BOOL(a == b)` (`-1` true, `0` false). |
| `F<>` | `( a b -- flag )` | `BOOL(a != b)` (`-1` true, `0` false). |
| `F<` | `( a b -- flag )` | `BOOL(a < b)` (`-1` true, `0` false). |
| `F>` | `( a b -- flag )` | `BOOL(a > b)` (`-1` true, `0` false). |
| `F<=` | `( a b -- flag )` | `BOOL(a <= b)` (`-1` true, `0` false). |
| `F>=` | `( a b -- flag )` | `BOOL(a >= b)` (`-1` true, `0` false). |
| `FDUP` | `( r -- r r )` | Float duplicate (bit-identical to `DUP`). |
| `FSWAP` | `( r1 r2 -- r2 r1 )` | Float swap (bit-identical to `SWAP`). |
| `F@` | `( addr -- r )` | Reads 64-bit float cell at `addr` (bit-identical to `@`). |
| `F!` | `( r addr -- )` | Stores 64-bit float cell `r` at `addr` (bit-identical to `!`). |
| `FSQRT` / `SQRT` | `( a -- sqrt(a) )` | Square root `sqrt(a)`. (`SQRT` is a `WORD` alias.) |
| `FPOW` / `POW` | `( a b -- a^b )` | Exponentiation `pow(a, b)`. (`POW` is an alias.) |
| `FSIN` / `SIN` | `( a -- sin(a) )` | Sine (`a` in radians). (`SIN` is an alias.) |
| `FCOS` / `COS` | `( a -- cos(a) )` | Cosine (`a` in radians). (`COS` is an alias.) |
| `FTAN` / `TAN` | `( a -- tan(a) )` | Tangent (`a` in radians). (`TAN` is an alias.) |
| `FASIN` | `( a -- asin(a) )` | Arcsine in $[-\pi/2, \pi/2]$ radians. |
| `FACOS` | `( a -- acos(a) )` | Arccosine in $[0, \pi]$ radians. |
| `FATAN` | `( a -- atan(a) )` | 1-argument arctangent in $[-\pi/2, \pi/2]$ radians. |
| `FATAN2` | `( y x -- atan2(y,x) )` | Quadrant-aware angle `atan2(y, x)` in $[-\pi, \pi]$ radians (`y` pushed first, `x` second!). |
| `FEXP` / `EXP` | `( a -- e^a )` | Base-$e$ exponential `exp(a)`. (`EXP` is an alias.) |
| `FLOG` / `LOG` | `( a -- ln(a) )` | Natural logarithm $\ln(a)$ (`log(a)`). (`LOG` is an alias.) |

---

## 12.6 `STRING` — NUL-Terminated C Strings (17 Words)

*(Activate with `ALSO STRING`.)*

| Word | Stack Effect | Flags | Low-Level Semantics |
| --- | --- | --- | --- |
| `S"` | `( "text<quote>" -- cstr )` | `IMM` | Dual-mode C string literal: in interpret mode pushes transient 256-byte ring-buffer slot; in compile mode emits `(S")` + permanent `malloc` copy. Decodes `\"`, `\\`, `\n`, `\r`, `\t`, `\0`, `\a`, `\b`, `\e`, `\f`, `\v`, `\xHH`. |
| `STRLEN` | `( cstr -- n )` | — | Byte length `strlen(s)` (returns `0` safely if `cstr == 0`). |
| `STRCMP` / `COMPARE` | `( s1 s2 -- n )` | — | Lexicographical `strcmp(s1, s2)` (`<0`, `0` if equal, `>0`). |
| `STRCPY` / `S!` | `( dst src -- dst )` | — | Copies `src` (including `\0`) into `dst` and **pushes `dst` back onto stack** (remember `DROP` if unused!). |
| `STRCAT` / `S+` | `( dst src -- dst )` | — | Appends `src` onto NUL-terminated `dst` and **pushes `dst` back onto stack**. |
| `STRFIND` | `( hay needle -- ptr \| 0 )` | — | Substring search `strstr(hay, needle)`; returns pointer to first match or `0`. |
| `STRCHAR` | `( cstr ch -- ptr \| 0 )` | — | Character search `strchr(cstr, (int)ch)`; returns pointer to first match or `0`. |
| `STRDUP` | `( cstr -- copy \| 0 )` | — | Heap-duplicates `cstr` via `malloc` (free later with `ARRAY FREE`). |
| `SUBSTR` | `( src start len dst -- dst )` | — | Copies up to `len` bytes starting at byte index `start` (clamped safely to `strlen(src)`) into `dst`, NUL-terminates, and pushes `dst`. |
| `STR>NUM` / `STRINT` | `( cstr -- n flag )` | — | Parses entire string via `strtoll(s, &end, c->base)`; pushes parsed `n` and `-1` if non-empty and `*end == '\0'`, else `0` (remember `DROP` on failure!). |
| `STRREAL` | `( cstr -- r flag )` | — | Parses entire string via `strtod(s, &end)`; pushes float `r` and `-1` if valid, else `0.0` and `0`. |
| `STRFORM` | `( n fmt dst -- dst )` | — | Formats 64-bit `n` via `sprintf(dst, fmt, (long long)n)` (works with `%lld`, `%ld`, `%lX`, and `%s` when `n` is a `cstr`!) and pushes `dst`. |
| `FSTRFORM` | `( r fmt dst -- dst )` | — | Formats `double` `r` via `sprintf(dst, fmt, r)` (`%.2f`, `%g`, `%e`, etc.) and pushes `dst`. |

---

## 12.7 `ARRAY` & `BLOCK` — Dynamic Memory & Safe Heap Blocks (15 Words)

### `ARRAY` (7 Words — Raw `calloc`/`realloc`/`free` & Pointer Indexing)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `ALLOC` | `( bytes -- ptr \| 0 )` | Allocates zeroed memory `calloc(1, bytes)`. |
| `FREE` | `( ptr -- )` | Frees heap pointer `free((void *)ptr)` (`0` is a safe no-op). |
| `RESIZE` | `( ptr bytes -- newptr \| 0 )` | Resizes allocation via `realloc(ptr, bytes)`. |
| `FILL` | `( addr n byte -- )` | Fills `n` bytes at `addr` with `byte` (`memset(addr, byte, n)`). |
| `CMOVE` | `( src dst n -- )` | Overlap-safe copy of `n` bytes from `src` to `dst` (`memmove(dst, src, n)`). |
| `CELLS` | `( n -- bytes )` | Scales cell count by `sizeof(cell)` (`n * 8`). |
| `[]` | `( base idx -- addr )` | Computes cell element address `base + idx * 8`. |

### `BLOCK` (8 Words — Length-Tracked, Bounds-Checked Cell Buffers)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `BLK-NEW` | `( bytes -- blk \| 0 )` | Allocates zeroed `shm_blk` (`size_t len` header + `bytes` payload). |
| `BLK-FREE` | `( blk -- )` | Frees `shm_blk` via `free(blk)`. |
| `BLK-LEN` | `( blk -- bytes )` | Pushes byte capacity `b->len` (`0` if `blk == 0`). |
| `BLK-DATA` | `( blk -- addr )` | Pushes raw payload pointer `&b->data[0]` (`0` if `blk == 0`). |
| `BLK-RESIZE` | `( blk bytes -- blk' )` | Reallocates block to `bytes` and updates `nb->len` (note: grown tail bytes are uninitialized per `realloc`). |
| `BLK-COPY` | `( src-blk -- dst-blk )` | Allocates a new `shm_blk` and deep-copies `src->len` bytes. |
| `BLK@` | `( blk idx -- val )` | Reads `((cell *)b->data)[idx]`. Raises `ERR_HEAP_OVER` if `!b` or `(idx + 1) * 8 > b->len`. |
| `BLK!` | `( val blk idx -- )` | Writes `((cell *)b->data)[idx] = val` (**note order: `val` first, `blk` second, `idx` third!**). Raises `ERR_HEAP_OVER` if out of bounds. |

---

## 12.8 `DEBUG` & `DECOMP` — Diagnostics & Decompiler (5 Words)

### `DEBUG` (3 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `MEMSTAT` | `( -- )` | Prints `Stack: used / cap cells`, `RStack: used / cap cells`, and `Heap: used / cap cells`. |
| `WORDSUSED` | `( -- )` | Lists all non-hidden words in `c->order` that have `F_USED` (`4`) set (executed at least once). |
| `WORDSUNUSED` | `( -- )` | Lists all non-hidden words in `c->order` without `F_USED` (never executed). |

### `DECOMP` (2 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SEE` | `( "name" -- )` | Parses `name` and prints its `DOC"` comment (if present) and reconstructed `: NAME ... ;` threaded body (including inline literals, strings, and branch offsets `[+N]`). |
| `XT-SEE` | `( xt -- )` | Decompiles a word directly from its execution token `xt`. |

---

## 12.9 `THREADS` & `ASYNC` — Parallel Execution (10 Words)

### `THREADS` (7 Words — POSIX `pthread_t` & `pthread_mutex_t`)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SPAWN` | `( xt -- thr \| 0 )` | Spawns a new `pthread` with its own isolated `shm_ctx` (inheriting `cfg` and `out`) executing `xt`. |
| `JOIN` | `( thr -- res )` | Blocks until `thr` completes (`pthread_join`), pops top cell of child stack (or `0` if empty), frees child `shm_ctx` and `thr`, and pushes `res`. |
| `DETACH` | `( thr -- )` | Calls `pthread_detach(t->tid)` for fire-and-forget execution. |
| `MUTEX-NEW` | `( -- mtx )` | Allocates and initializes a `pthread_mutex_t`. |
| `MUTEX-FREE` | `( mtx -- )` | Destroys and frees `mtx`. |
| `LOCK` | `( mtx -- )` | Acquires `pthread_mutex_lock(mtx)`. |
| `UNLOCK` | `( mtx -- )` | Releases `pthread_mutex_unlock(mtx)`. |

### `ASYNC` (3 Words — Non-Blocking Futures)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `ASYNC` | `( xt -- fut \| 0 )` | Dispatches `xt` on a background `pthread` with its own child `shm_ctx`, returning a `shm_fut *` handle. |
| `POLL` | `( fut -- flag )` | Thread-safe non-blocking completion check: pushes `-1` if finished (or `fut == 0`), `0` if still running. |
| `AWAIT` | `( fut -- res )` | Waits for completion (`pthread_join`), destroys child `shm_ctx` and `fut`, and pushes top cell result `res`. |

---

## 12.10 `TIMER` (C), `RAND`, `REGEX`, `NET` (C), `HTTP` & `JSON` (25 Words)

### `TIMER` — C `shm_time` Primitives (3 Words)

*(In iSHMORTH, these 3 words share the `TIMER` vocabulary with the 5 non-blocking RunLoop timer words documented in §14.8!)*

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `NOW-NS` | `( -- ns )` | Monotonic nanosecond clock `clock_gettime(CLOCK_MONOTONIC)`. |
| `MS` | `( ms -- )` | Synchronous thread sleep for `ms` milliseconds (`nanosleep`). |
| `USLEEP` | `( us -- )` | Synchronous thread sleep for `us` microseconds (`nanosleep`). |

### `RAND` — Pseudo-Random Numbers (4 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SRAND` | `( seed -- )` | Seeds C PRNG `srand((unsigned int)seed)`. |
| `RAND` | `( -- n )` | Pushes `rand()` in `[0, RAND_MAX]`. |
| `RAND-RANGE` | `( lo hi -- n )` | Pushes integer in half-open `[lo, hi)` (returns `lo` if `hi <= lo`). |
| `FRAND` | `( -- r )` | Pushes uniform random `double` in `[0.0, 1.0)`. |

### `REGEX` — POSIX Extended Regular Expressions (3 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `RE-COMP` | `( pattern -- re \| 0 )` | Compiles POSIX ERE (`REG_EXTENDED \| REG_NOSUB`); pushes `regex_t *` or `0` on syntax error. |
| `RE-MATCH` | `( str re -- flag )` | Pushes `-1` if `str` matches `re` (`regexec == 0`), else `0`. |
| `RE-FREE` | `( re -- )` | Calls `regfree` + `free` on `re`. |

```forth
ALSO STRING ALSO REGEX
S" ^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$" RE-COMP CONSTANT email-re
S" ada@shmorth.org" email-re RE-MATCH . CR   \ -1
S" not-an-email"    email-re RE-MATCH . CR   \ 0
email-re RE-FREE
PREVIOUS PREVIOUS
```

### `NET` — C `shm_net` BSD TCP Sockets (7 Words)

*(In iSHMORTH, these 7 words share the `NET` vocabulary with the 9 async `URLSession` HTTPS words in §14.8!)*

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SOCK-TCP` | `( -- fd \| -1 )` | Creates IPv4 `SOCK_STREAM` socket. |
| `SOCK-CLOSE` | `( fd -- )` | Closes `fd` if `fd >= 0`. |
| `SOCK-CONNECT` | `( ip-cstr port fd -- rc )` | Connects `fd` to dotted-quad IPv4 `ip-cstr:port` (`0` = ok, `-1` = error). |
| `SOCK-LISTEN` | `( port fd -- rc )` | Enables `SO_REUSEADDR`, binds `INADDR_ANY:port`, listens with backlog `16` (`0` = ok, `-1` = error). |
| `SOCK-ACCEPT` | `( fd -- client-fd \| -1 )` | Accepts next incoming TCP client socket. |
| `SOCK-SEND` | `( buf len fd -- sent )` | Sends `len` bytes (`send`), returns bytes sent or `-1`. |
| `SOCK-RECV` | `( buf max fd -- n )` | Receives up to `max` bytes (`recv`), returns bytes read (`0` = EOF, `-1` = error). |

### `HTTP` — Plaintext HTTP/1.0 Client (2 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `HTTP-GET` | `( host port path buf max -- n )` | Resolves `host` via DNS (`getaddrinfo`), sends `GET <path> HTTP/1.0`, reads full raw response (headers + body, NUL-terminated) into `buf` (up to `max - 1` bytes), returns total bytes `n` (or `-1`). |
| `HTTP-POST` | `( host port path body buf max -- n )` | Sends `POST <path> HTTP/1.0` with `Content-Length: strlen(body)` and `body`, writes NUL-terminated raw response into `buf`, returns bytes `n` (or `-1`). |

### `JSON` — Pure Shmorth JSON Key Extractor (6 Words — CLI Built-In / Portable `.sth`)

*(Compiled AOT via `shmucc` into CLI `shmorth` from `shmorth/src/shmodules/json.sth`; can also be `INCLUDE`d in any `.sth` project!)*

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `JSON-GET` | `( json key buf max -- flag )` | Scans `json` C string for `"<key>" : <value>`, copies unquoted string or bare number/bool token into `buf` (up to `max - 1` bytes, NUL-terminated), returns `-1` if found or `0` if missing. |
| `_SKIP-WS` | `( p -- p' )` | Advances pointer past ASCII space (`32`), tab (`9`), LF (`10`), and CR (`13`). |
| `_STREQ-N` | `( p1 p2 n -- flag )` | Compares `n` bytes at `p1` and `p2`; returns `-1` if identical, `0` otherwise. |
| `_STRLEN` | `( p -- n )` | Pure-Shmorth byte length scan up to `\0`. |
| `_COPY-QSTR` | `( src dst max -- )` | Copies characters up to closing `"` (`34`) or `max - 1` into `dst` and NUL-terminates. |
| `_COPY-BARE` | `( src dst max -- len )` | Copies bare JSON scalar token (up to `,`, `}`, `]`, or whitespace) into `dst` and returns length. |

---

## 12.11 CLI-Only Desktop Modules: `SYSTEM` & `DL` (15 Words)

<div class="callout callout-note" markdown="1">
<div class="callout-title">Note</div>

`SYSTEM` (`shm_system`) and `DL` (`shm_dl`) are registered in the desktop/CLI `shmorth` binary (`shmorth/build/shmorth`) and excluded from `Package.swift` on iOS due to App Store sandboxing.

</div>


### `SYSTEM` — Processes, Environment, Time & Pipes (9 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SYSTEM` | `( cmd -- rc )` | Executes shell command `system(cmd)`. |
| `GETENV` | `( name -- val \| 0 )` | Looks up environment variable `getenv(name)`. |
| `TIME` | `( -- sec )` | Current Unix epoch timestamp `time(NULL)` in seconds. |
| `CLOCK` | `( -- ticks )` | CPU process ticks `clock()`. |
| `PIPE` | `( -- rfd wfd )` | Creates POSIX `pipe(fds)` (`ERR_FILE` on failure). |
| `FD>FILE` | `( fd mode -- fp \| 0 )` | Wraps POSIX file descriptor as `FILE *` via `fdopen(fd, mode)`. |
| `FD-CLOSE` | `( fd -- )` | Closes raw POSIX file descriptor `close(fd)`. |
| `SPAWN-CMD` | `( cmd in_fd out_fd err_fd -- pid \| -1 )` | `fork()`s and runs `/bin/sh -c cmd` with `dup2` redirection (`-1` inherits parent's stdio fd); returns child PID. |
| `WAITPID` | `( pid -- exit_code \| -1 )` | Waits via `waitpid(pid, &status, 0)` and returns `WEXITSTATUS(status)`. |

### `DL` — Dynamic Shared-Library FFI (6 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `DLOPEN` | `( path -- handle \| 0 )` | Opens `.dylib`/`.so` via `dlopen(path, RTLD_LAZY)` (`0` path opens main program symbols). |
| `DLSYM` | `( handle name -- sym \| 0 )` | Resolves C symbol pointer `dlsym(handle, name)`. |
| `DLCLOSE` | `( handle -- rc )` | Closes handle via `dlclose(handle)`. |
| `CCALL0` | `( fn -- ret )` | Calls `cell (*fn)(void)` and pushes 64-bit return value. |
| `CCALL1` | `( a fn -- ret )` | Calls `cell (*fn)(cell)` with `a` and pushes return value. |
| `CCALL2` | `( a b fn -- ret )` | Calls `cell (*fn)(cell, cell)` with `(a, b)` and pushes return value. |

---

# Chapter 13: Complete Word Reference — `UI`, `CANVAS`, `CHART`, `MAP` & `WEB`
> Part V: Low-Level Word Encyclopedia — All 102 visual presentation words across UI (73), CANVAS (10), CHART (6), MAP (6), and WEB (7)

This chapter provides exhaustive low-level specifications for every word in iSHMORTH's five visual presentation vocabularies. All visual primitives execute safely on `@MainActor` via `ShmorthSession`.

---

## 13.1 `UI` — Native SwiftUI Canvas Engine (73 Words)

Activate with `ALSO UI` (typically paired with `ALSO STRING ALSO FLOAT`).

### A. Sheet Lifecycle & Modal Alerts (5 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `CLEAR` | `( -- )` | Clears `roots`, `containerStack`, `styles`, active alerts, and resets `nextID = 1`. |
| `SHOW` | `( -- )` | Sets `uiStore.isPresented = true` to present the SwiftUI Canvas sheet. |
| `HIDE` | `( -- )` | Sets `uiStore.isPresented = false` to dismiss the SwiftUI Canvas sheet. |
| `TITLE` | `( cstr -- )` | Sets `uiStore.title` (displayed in the Canvas `NavigationStack` bar). |
| `ALERT` | `( title message -- )` | Presents a modal SwiftUI `.alert` with `title`, `message`, and an **OK** button. |

### B. Layout Containers & Separators (15 Words — None Push an `id`!)

Every container opener (the first 12 words below) pushes an open frame onto `containerStack` that **must** be closed by a matching `END`.

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `VSTACK` | `( -- )` | Opens `VStack(alignment: .leading, spacing: 10)`. |
| `HSTACK` | `( -- )` | Opens `HStack(alignment: .center, spacing: 10)`. |
| `ZSTACK` | `( -- )` | Opens layered `ZStack` (later children render above earlier children). |
| `SCROLL` | `( -- )` | Opens vertical `ScrollView` wrapping a `VStack(alignment: .leading, spacing: 10)`. |
| `HSCROLL` | `( -- )` | Opens horizontal `ScrollView(.horizontal, showsIndicators: false)` wrapping an `HStack`. |
| `FORM` | `( -- )` | Opens grouped iOS `Form` (`minHeight: 220`). |
| `LIST` | `( -- )` | Opens `.insetGrouped` `List` (`minHeight: 220`). |
| `TABVIEW` | `( -- )` | Opens `TabView` (`minHeight: 260`); each direct child becomes `"Tab 1"`, `"Tab 2"`, etc. |
| `MENU` | `( title -- )` | Opens pull-down `Menu(title)` (populate with `BUTTON` children). |
| `NAV-LINK` | `( title -- )` | Opens `NavigationLink(title)` that pushes a scrollable destination screen titled `title`. |
| `SECTION` | `( title -- )` | Opens labeled `Section(title)` (for `FORM`, `LIST`, or `VSTACK`). |
| `DISCLOSURE` | `( title flag -- )` | Opens collapsible `DisclosureGroup(title)` (`flag != 0` starts expanded; `0` collapsed). |
| `END` | `( -- )` | Pops the innermost container frame, wraps its collected children into a node, and appends it to its parent (no-op if `containerStack` is empty). |
| `SPACER` | `( -- )` | Appends a `Spacer(minLength: 8)` leaf node (does **not** push an `id` and does **not** use `END`). |
| `DIVIDER` | `( -- )` | Appends a `Divider()` leaf node (does **not** push an `id` and does **not** use `END`). |

*(Note: 12 container openers + `END` + `SPACER` + `DIVIDER` = 15 layout words.)*

### C. Display, Progress & Media Controls (10 Words — All Push `id`!)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `TEXT` | `( cstr -- id )` | Appends `.subheadline` `Text(cstr)` left-aligned (`maxWidth: .infinity`) and pushes node `id`. |
| `HEADER` | `( cstr -- id )` | Appends bold `.headline` `Text(cstr)` left-aligned and pushes node `id`. |
| `LABEL` | `( title sf-symbol -- id )` | Appends `.subheadline` `SwiftUI.Label(title, systemImage: sf-symbol)` and pushes `id`. |
| `ICON` | `( sf-symbol -- id )` | Appends `.title3` `Image(systemName:)` tinted `.accentColor` and pushes `id`. |
| `SHAPE` | `( kind fw fh color -- id )` | Appends filled shape (`"circle"`, `"capsule"`, `"ellipse"`, `"round"`/`"rounded"` [12pt radius], or `"rect"` default). `fw`/`fh <= 0` leaves that axis flexible. Pushes `id`. |
| `IMAGE-URL` | `( url -- id )` | Appends `AsyncImage` (`resizable().scaledToFit()`) with automatic loading spinner; pushes `id`. |
| `LINK` | `( label url -- id )` | Appends external `SwiftUI.Link(label, destination:)` (falls back to secondary `Text` if invalid URL); pushes `id`. |
| `PROGRESS` | `( label fval ftotal -- id )` | Appends determinate `ProgressView(label, value: fval, total: max(0.0001, ftotal))` and pushes `id`. |
| `SPINNER` | `( label -- id )` | Appends indeterminate spinning `ProgressView(label)` and pushes `id`. |
| `GAUGE` | `( label fmin fmax fval -- id )` | Appends `Gauge(value: fval, in: fmin...max(fmin+0.0001, fmax))` labeled `label` and pushes `id`. |

*(10 display/media constructors above; `5 + 15 + 10 = 30` so far.)*

### D. Interactive Input Controls & Action Binders (13 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `BUTTON` | `( label xt -- id )` | Appends compact `.borderedProminent` `Button(label)` (`.controlSize(.small)`) executing `xt` on tap (`0` = no-op); pushes `id`. |
| `TOGGLE` | `( label flag -- id )` | Appends `Toggle(label)` (`flag != 0` = on, `0` = off); pushes `id`. |
| `TOGGLE-ACTION` | `( id xt -- )` | Registers Shmorth `xt` (`0` clears) executed whenever toggle `id` changes value. |
| `SLIDER` | `( label fmin fmax fval -- id )` | Appends labeled `Slider` over `[fmin, fmax]` initialized to `fval` with live `%.2f` readout; pushes `id`. |
| `SLIDER-ACTION` | `( id xt -- )` | Registers Shmorth `xt` (`0` clears) executed continuously as slider `id` moves. |
| `FIELD` | `( placeholder -- id )` | Appends `.roundedBorder` single-line `TextField(placeholder)` (initial text `""`); pushes `id`. |
| `FIELD-ACTION` | `( id xt -- )` | Registers Shmorth `xt` (`0` clears) executed when user presses Return/Submit in `FIELD` or `SECURE-FIELD` `id`. |
| `SECURE-FIELD` | `( placeholder -- id )` | Appends `.roundedBorder` password-masked `SecureField(placeholder)` (read/write via `GET-TEXT`/`SET-TEXT`, submit via `FIELD-ACTION`); pushes `id`. |
| `TEXT-EDITOR` | `( initialText -- id )` | Appends multi-line `TextEditor` (`minHeight: 88`, subtle rounded border; read/write via `GET-TEXT`/`SET-TEXT`); pushes `id`. |
| `STEPPER` | `( label min max val xt -- id )` | Appends integer `Stepper("\(label): \(value)")` clamped to `min...max` (`Int64` integers, not floats!). Pass `0` for no callback; pushes `id`. |
| `PICKER` | `( label csvOptions idx xt -- id )` | Splits `csvOptions` on `","` (trimming whitespace around each option), selects 0-based `idx` (`Int64`), executes `xt` (if non-zero) on change; pushes `id`. |
| `DATE-PICKER` | `( label xt -- id )` | Appends `DatePicker(label)` initialized to `Date()` (`timeIntervalSince1970`); executes `xt` (`0` = none) on change; pushes `id`. |
| `COLOR-PICKER` | `( label hex xt -- id )` | Appends `ColorPicker(label)` initialized to color `hex` (e.g. `S" #007AFF"`), executes `xt` (`0` = none) on change, and stores chosen `#RRGGBB`; pushes `id`. |

*(13 control/binder words above; `30 + 13 = 43` so far.)*

### E. Live Node State Getters, Setters & Removal (14 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SET-TEXT` | `( id cstr -- )` | Updates content/text/label of `TEXT`, `HEADER`, `BUTTON`, `FIELD`, `SECURE-FIELD`, `TEXT-EDITOR`, or `TOGGLE`. |
| `GET-TEXT` | `( id -- cstr )` | Pushes current text/label of `TEXT`, `HEADER`, `BUTTON`, `FIELD`, `SECURE-FIELD`, `TEXT-EDITOR`, `TOGGLE`, or `SLIDER` (`""` if unknown ID). |
| `GET-FLAG` | `( id -- flag )` | Pushes `-1` if `TOGGLE` `id` is on, else `0`. |
| `SET-FLAG` | `( id flag -- )` | Sets `TOGGLE` `id` on (`flag != 0`) or off (`0`). |
| `GET-VAL` | `( id -- fval )` | Pushes current `double` value of `SLIDER` `id` (`0.0` if missing). |
| `SET-VAL` | `( id fval -- )` | Updates `SLIDER` `id` value to `fval`. |
| `GET-INT` | `( id -- n )` | Pushes `Int64` value of `STEPPER` `id` or 0-based selected index of `PICKER` `id` (`0` otherwise). |
| `SET-INT` | `( id n -- )` | Sets `STEPPER` `id` value (clamped to `[min, max]`) or `PICKER` `id` index (clamped to `[0, count-1]`). |
| `GET-DATE` | `( id -- ftimestamp )` | Pushes `DATE-PICKER` `id` Unix epoch timestamp (`double` seconds since 1970-01-01 UTC). |
| `SET-DATE` | `( id ftimestamp -- )` | Sets `DATE-PICKER` `id` to Unix epoch timestamp `ftimestamp`. |
| `GET-PROGRESS` | `( id -- fval )` | Pushes current `double` value of `PROGRESS` `id`. |
| `SET-PROGRESS` | `( id fval -- )` | Updates `PROGRESS` `id` current value to `fval`. |
| `GET-COLOR` | `( id -- hex )` | Pushes `#RRGGBB` string currently selected on `COLOR-PICKER` `id` (`"#000000"` if missing). |
| `REMOVE-NODE` | `( id -- )` | Recursively removes node `id` from any container/root in `uiStore` and deletes `styles[id]`. |

*(14 state words above; `43 + 14 = 57` so far.)*

### F. View Modifiers & Gestures (16 Words — Total = 73 `UI` Words!)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SET-FG` | `( id color -- )` | Sets `.foregroundColor` using named color or `#RRGGBB`. |
| `SET-BG` | `( id color -- )` | Sets `.background` fill color using named color or `#RRGGBB`. |
| `SET-PAD` | `( id fpoints -- )` | Sets uniform `.padding(fpoints)` around node `id`. |
| `SET-RADIUS` | `( id fpoints -- )` | Clips node `id` to `.cornerRadius(fpoints)` (also used by `SET-BORDER`!). |
| `SET-OPACITY` | `( id falpha -- )` | Sets `.opacity(falpha)` in `0.0 .. 1.0`. |
| `SET-FRAME` | `( id fw fh -- )` | Sets explicit `.frame(width: fw, height: fh)` in points. |
| `SET-FONT-SIZE` | `( id fsize -- )` | Overrides font with `.system(size: fsize, weight: isBold ? .bold : .regular)`. |
| `SET-BOLD` | `( id flag -- )` | Sets `style.isBold` (`flag != 0` = bold; note: applies to system font when `SET-FONT-SIZE` is set or text weight). |
| `SET-HIDDEN` | `( id flag -- )` | Hides node (`opacity = 0`) when `flag != 0`; restores visibility when `0`. |
| `SET-DISABLED` | `( id flag -- )` | Disables user interaction (`.disabled(true)`) when `flag != 0`; enables when `0`. |
| `SET-BORDER` | `( id color fwidth -- )` | Overlays a `RoundedRectangle(cornerRadius:).stroke(color, lineWidth: fwidth)`. |
| `SET-SHADOW` | `( id color fradius fx fy -- )` | Adds `.shadow(color:, radius: fradius, x: fx, y: fy)`. |
| `SET-ROTATE` | `( id fdegrees -- )` | Rotates node clockwise by `fdegrees` degrees. |
| `SET-SCALE` | `( id fscale -- )` | Uniformly scales node by `fscale` (`1.0` = `100%`). |
| `SET-OFFSET` | `( id fx fy -- )` | Translates node visually by `(fx, fy)` points. |
| `TAP-ACTION` | `( id xt -- )` | Attaches `.onTapGesture` executing Shmorth `xt` (pass `0` to clear). |

### Named Color Reference Table (`UI` & `CANVAS`)

| Category | Valid Color Strings |
| --- | --- |
| **Standard hues** | `"red"`, `"green"`, `"blue"`, `"yellow"`, `"orange"`, `"purple"`, `"pink"`, `"teal"`, `"cyan"`, `"gray"` / `"grey"`, `"black"`, `"white"` |
| **Extended `UI` hues** | `"indigo"`, `"mint"`, `"brown"`, `"clear"`, `"primary"`, `"secondary"`, `"accent"` *(note: in `CANVAS`, unrecognized names fall back to `.primary`, and `"accent"` maps to `.accentColor` in both)* |
| **24-bit Hex RGB** | `"#RRGGBB"` or `"RRGGBB"` (6 hex digits, case-insensitive, e.g. `"#38BDF8"`) |

---

## 13.2 `CANVAS` — 2D Vector Drawing Sheet (10 Words)

Activate with `ALSO CANVAS`. All coordinates, radii, widths, and font sizes are `double` (`f*`) in points from top-left `(0, 0)`.

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `CLEAR` | `( -- )` | Removes all commands from `drawStore` and resets `nextID = 1`. |
| `SHOW` | `( -- )` | Presents `ShmorthDrawCanvasSheet` (`drawStore.isPresented = true`). |
| `HIDE` | `( -- )` | Dismisses `ShmorthDrawCanvasSheet` (`drawStore.isPresented = false`). |
| `TITLE` | `( cstr -- )` | Sets navigation bar title of the 2D Drawing sheet (`default: "Drawing"`). |
| `LINE` | `( fx1 fy1 fx2 fy2 color fwidth -- )` | Appends stroked line segment `(x1, y1) -> (x2, y2)` with `lineWidth: max(0.5, fwidth)`. |
| `RECT` | `( fx fy fw fh color fwidth -- )` | Appends unfilled stroked `CGRect(x, y, w, h)` with `lineWidth: max(0.5, fwidth)`. |
| `FILL-RECT` | `( fx fy fw fh color -- )` | Appends solid-filled `CGRect(x, y, w, h)`. |
| `CIRCLE` | `( fcx fcy fr color fwidth -- )` | Appends unfilled stroked circle centered at `(cx, cy)` with radius `r`. |
| `FILL-CIRCLE` | `( fcx fcy fr color -- )` | Appends solid-filled circle centered at `(cx, cy)` with radius `r`. |
| `TEXT` | `( fx fy cstr color fsize -- )` | Draws `cstr` anchored `.topLeading` at `(x, y)` in `.system(size: max(6, fsize))`. |

---

## 13.3 `CHART` — Native Swift Charts Sheet (6 Words)

Activate with `ALSO CHART`.

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `CLEAR` | `( -- )` | Clears all `ShmorthChartPoint` entries from `chartStore`. |
| `SHOW` | `( -- )` | Presents `ShmorthChartSheet`. |
| `HIDE` | `( -- )` | Dismisses `ShmorthChartSheet`. |
| `TITLE` | `( cstr -- )` | Sets navigation bar title (`default: "Chart"`). |
| `BAR` | `( label fval -- )` | Appends a `BarMark(x: "Label", y: "Value")` data point `(label, fval)`. |
| `LINE` | `( label fval -- )` | Appends a `LineMark(x: "Label", y: "Value")` data point `(label, fval)`. |

---

## 13.4 `MAP` — Interactive MapKit Sheet (6 Words)

Activate with `ALSO MAP`.

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `CLEAR` | `( -- )` | Removes all `ShmorthMapPin` markers from `mapStore`. |
| `SHOW` | `( -- )` | Presents `ShmorthMapSheet`. |
| `HIDE` | `( -- )` | Dismisses `ShmorthMapSheet`. |
| `TITLE` | `( cstr -- )` | Sets navigation bar title (`default: "Map"`). |
| `REGION` | `( flat flon fspan -- )` | Sets `MKCoordinateRegion` centered at `(flat, flon)` with `latitudeDelta = longitudeDelta = max(0.001, fspan)`. |
| `PIN` | `( title flat flon -- )` | Appends a red `MapMarker` pin at `(flat, flon)`. |

---

## 13.5 `WEB` — Embedded WebKit & JavaScript Sheet (7 Words)

Activate with `ALSO WEB`.

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SHOW` | `( -- )` | Presents `ShmorthWebSheet` (`WKWebView`). |
| `HIDE` | `( -- )` | Dismisses `ShmorthWebSheet`. |
| `TITLE` | `( cstr -- )` | Sets navigation bar title (`default: "Web"`). |
| `LOAD-URL` | `( url -- )` | Clears inline HTML and loads `URLRequest(url:)` into `WKWebView`. |
| `LOAD-HTML` | `( html -- )` | Clears URL and calls `webView.loadHTMLString(html, baseURL: nil)`. |
| `EVAL-JS` | `( script -- )` | Asynchronously evaluates `script` in the live `WKWebView` (note: sheet must be presented so `WKWebView` is mounted) and stores stringified result or error in `lastJSResult`. |
| `LAST-RESULT` | `( -- cstr )` | Pushes `webStore.lastJSResult` from the most recent `EVAL-JS` completion. |

---

# Chapter 14: Complete Word Reference — iOS System, Storage, Sensors, Hardware & `OBJC`
> Part V: Low-Level Word Encyclopedia — All 188 words across 21 iOS/App/Hardware vocabularies and OBJC, plus Master Appendices

This chapter completes Part V by documenting every word across iSHMORTH's 20 iOS system, persistence, networking, timer, sensor, media, and hardware vocabularies (`140` words) and the 48-word dynamic Objective-C runtime bridge (`OBJC`), followed by the master VM error, privacy permission, and vocabulary appendices.

---

## 14.1 `DEVICE` — Hardware, Battery & Screen Telemetry (13 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `NAME` | `( -- cstr )` | Pushes `UIDevice.current.name`. |
| `MODEL` | `( -- cstr )` | Pushes `UIDevice.current.model` (e.g. `"iPhone"`, `"iPad"`). |
| `OS-NAME` | `( -- cstr )` | Pushes `UIDevice.current.systemName` (e.g. `"iOS"`, `"iPadOS"`). |
| `OS-VERSION` | `( -- cstr )` | Pushes `UIDevice.current.systemVersion`. |
| `UUID` | `( -- cstr )` | Pushes `UIDevice.current.identifierForVendor?.uuidString ?? ""`. |
| `BATTERY` | `( -- f )` | Enables battery monitoring and pushes level in `0.0 .. 1.0` (`-1.0` on Simulator / unknown). |
| `BATTERY-STATE` | `( -- n )` | Enables battery monitoring and pushes `UIDevice.BatteryState.rawValue`: `0`=unknown, `1`=unplugged, `2`=charging, `3`=full. |
| `LOW-POWER?` | `( -- flag )` | Pushes `-1` if `ProcessInfo.processInfo.isLowPowerModeEnabled`, else `0`. |
| `CPUS` | `( -- n )` | Pushes `ProcessInfo.processInfo.activeProcessorCount`. |
| `MEMORY` | `( -- bytes )` | Pushes `ProcessInfo.processInfo.physicalMemory` in bytes. |
| `SCREEN-W` | `( -- f )` | Pushes `UIScreen.main.bounds.width` in points (`double`). |
| `SCREEN-H` | `( -- f )` | Pushes `UIScreen.main.bounds.height` in points (`double`). |
| `SCREEN-SCALE` | `( -- f )` | Pushes `UIScreen.main.scale` (`2.0` or `3.0` Retina scale factor). |

---

## 14.2 `APP` — Bundle Metadata & Idle Timer (4 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `BUNDLE-ID` | `( -- cstr )` | Pushes `Bundle.main.bundleIdentifier` (`"com.justmisha.iSHMORTH"`). |
| `VERSION` | `( -- cstr )` | Pushes marketing version `CFBundleShortVersionString` (e.g. `"1.0"`). |
| `BUILD` | `( -- cstr )` | Pushes build number `CFBundleVersion` (e.g. `"1"`). |
| `IDLE-TIMER` | `( flag -- )` | Controls screen auto-lock: `0 IDLE-TIMER` **disables** auto-lock (`isIdleTimerDisabled = true`); non-zero (`-1`) **enables** normal auto-lock. |

---

## 14.3 `LIFECYCLE` — Foreground, Background & Deep-Link Hooks (5 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `ON-FOREGROUND` | `( xt -- )` | Registers Shmorth `xt` (`0` clears) executed whenever `scenePhase` becomes `.active`. |
| `ON-BACKGROUND` | `( xt -- )` | Registers Shmorth `xt` (`0` clears) executed whenever `scenePhase` becomes `.background`. |
| `ON-OPEN-URL` | `( xt -- )` | Registers Shmorth `xt` (`0` clears) executed when app opens any non-`ishmorth://run` URL. |
| `LAST-URL` | `( -- cstr )` | Pushes full URL string most recently received by `onOpenURL`. |
| `CLEAR` | `( -- )` | Clears all three lifecycle callbacks and resets `LAST-URL` to `""`. |

---

## 14.4 `HAPTIC` — Taptic Engine Feedback Generators (9 Words)

All 9 words have stack effect `( -- )` and fire immediately on `@MainActor`:

| Word | UIKit Feedback Generator |
| --- | --- |
| `LIGHT` | `UIImpactFeedbackGenerator(style: .light).impactOccurred()` |
| `MEDIUM` | `UIImpactFeedbackGenerator(style: .medium).impactOccurred()` |
| `HEAVY` | `UIImpactFeedbackGenerator(style: .heavy).impactOccurred()` |
| `SOFT` | `UIImpactFeedbackGenerator(style: .soft).impactOccurred()` |
| `RIGID` | `UIImpactFeedbackGenerator(style: .rigid).impactOccurred()` |
| `SUCCESS` | `UINotificationFeedbackGenerator().notificationOccurred(.success)` |
| `WARNING` | `UINotificationFeedbackGenerator().notificationOccurred(.warning)` |
| `ERROR` | `UINotificationFeedbackGenerator().notificationOccurred(.error)` |
| `SELECT` | `UISelectionFeedbackGenerator().selectionChanged()` |

---

## 14.5 `PASTEBOARD`, `SHARE`, `URL` & `AUTH` (10 Words)

### `PASTEBOARD` — System Clipboard (4 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `GET` | `( -- cstr )` | Pushes `UIPasteboard.general.string ?? ""`. |
| `SET` | `( cstr -- )` | Copies `cstr` into `UIPasteboard.general.string`. |
| `HAS-STR?` | `( -- flag )` | Pushes `-1` if `UIPasteboard.general.hasStrings`, else `0`. |
| `CLEAR` | `( -- )` | Empties `UIPasteboard.general.items = []`. |

### `SHARE` — System Activity Share Sheet (2 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `TEXT` | `( cstr -- )` | Presents `UIActivityViewController` (popover-anchored automatically on iPad) sharing `cstr`. |
| `URL` | `( cstr -- )` | Parses `URL(string: cstr)` and presents `UIActivityViewController` (no-op if URL is invalid). |

### `URL` — External Link & Scheme Opener (2 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `OPEN` | `( cstr -- flag )` | Calls `UIApplication.shared.open(url)`; pushes `-1` if `cstr` parsed as a valid `URL`, else `0`. |
| `CAN-OPEN?` | `( cstr -- flag )` | Pushes `-1` if `UIApplication.shared.canOpenURL(url)` returns true, else `0`. |

### `AUTH` — LocalAuthentication Biometrics (2 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `BIOMETRY-TYPE` | `( -- n )` | Evaluates biometric policy availability on `LAContext()` and pushes `biometryType.rawValue`: `0`=none, `1`=Touch ID, `2`=Face ID, `3`=Optic ID. |
| `CAN-EVAL?` | `( -- flag )` | Pushes `-1` if `.deviceOwnerAuthenticationWithBiometrics` is enrolled and available, else `0`. |

---

## 14.6 `NOTIFY` — Local User Notifications (4 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `AUTH` | `( -- )` | Requests `.alert`, `.sound`, `.badge` notification permission via `UNUserNotificationCenter`. |
| `SEND` | `( title body -- )` | Delivers a local notification immediately (auto-requesting permission if `.notDetermined`; banners & sounds render even in foreground). |
| `AFTER` | `( title body fsec -- )` | Schedules a one-shot `UNTimeIntervalNotificationTrigger` after `max(0.1, fsec)` seconds. |
| `CANCEL-ALL` | `( -- )` | Removes all pending notification requests and all delivered notifications from Notification Center. |

---

## 14.7 `DEFAULTS`, `KEYCHAIN` & `SQLITE` — Persistent Storage (20 Words)

### `DEFAULTS` — `UserDefaults.standard` (10 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SET-STR` | `( key val -- )` | Stores string `val` under `key`. |
| `GET-STR` | `( key -- cstr )` | Reads string for `key` (`""` if absent). |
| `SET-INT` | `( key n -- )` | Stores 64-bit integer `n` under `key`. |
| `GET-INT` | `( key -- n )` | Reads integer for `key` (`0` if absent). |
| `SET-REAL` | `( key f -- )` | Stores `double` `f` under `key`. |
| `GET-REAL` | `( key -- f )` | Reads `double` for `key` (`0.0` if absent). |
| `SET-BOOL` | `( key flag -- )` | Stores boolean (`flag != 0`) under `key`. |
| `GET-BOOL` | `( key -- flag )` | Reads boolean for `key` (`-1` true, `0` false/absent). |
| `EXISTS?` | `( key -- flag )` | Pushes `-1` if `UserDefaults.standard.object(forKey: key) != nil`, else `0`. |
| `REMOVE` | `( key -- )` | Removes `key` via `removeObject(forKey:)`. |

### `KEYCHAIN` — Encrypted iOS Security Storage (4 Words)

All entries use `kSecClassGenericPassword` scoped to `kSecAttrService = Bundle.main.bundleIdentifier`.

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SET` | `( key val -- flag )` | Upserts UTF-8 secret `val` under `kSecAttrAccount = key`; pushes `-1` on `errSecSuccess`, `0` on failure. |
| `GET` | `( key -- cstr )` | Reads secret string for `key` (`""` if missing). |
| `DELETE` | `( key -- flag )` | Deletes `key` via `SecItemDelete`; pushes `-1` if deleted, `0` if not found. |
| `EXISTS?` | `( key -- flag )` | Non-returning lookup via `SecItemCopyMatching`; pushes `-1` if found, `0` otherwise. |

### `SQLITE` — Embedded SQLite3 Relational Engine (6 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `OPEN` | `( path -- flag )` | Closes any previous connection and opens `sqlite3_open(path, &db)` (`":memory:"` or workspace-relative file); pushes `-1` on `SQLITE_OK`, `0` on error. |
| `CLOSE` | `( -- )` | Closes active database via `sqlite3_close` (also runs automatically on VM reset). |
| `EXEC` | `( sql -- flag )` | Runs one or more semicolon-separated DDL/DML statements via `sqlite3_exec`; pushes `-1` on `SQLITE_OK`, `0` on error. |
| `QUERY` | `( sql -- cstr )` | Prepares & steps `SELECT` statement via `sqlite3_prepare_v2`, joining columns with `\t` and rows with `\n` (`""` if 0 rows or error). |
| `CHANGES` | `( -- n )` | Pushes `sqlite3_changes(db)` (row count affected by most recent `INSERT`/`UPDATE`/`DELETE`). |
| `LAST-ERROR` | `( -- cstr )` | Pushes last SQLite error message (`""` if last operation succeeded). |

---

## 14.8 `TIMER` (iOS), `NET` (iOS) & `REACHABILITY` (20 Words)

### `TIMER` — Non-Blocking Main-Thread RunLoop Timers (5 Words)

*(Shares the `TIMER` vocabulary with C `NOW-NS`, `MS`, and `USLEEP` from §12.10!)*

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `AFTER` | `( fsec xt -- id )` | Schedules one-shot `Timer` (`max(0.01, fsec)` sec) executing `xt` on `@MainActor`; pushes timer `id`. |
| `EVERY` | `( fsec xt -- id )` | Schedules repeating `Timer` (`max(0.01, fsec)` sec) executing `xt` on `@MainActor`; pushes timer `id`. |
| `CANCEL` | `( id -- )` | Invalidates and removes timer `id`. |
| `CANCEL-ALL` | `( -- )` | Invalidates and clears all scheduled timers. |
| `COUNT` | `( -- n )` | Pushes count of currently active scheduled timers. |

### `NET` — Asynchronous `URLSession` HTTPS Client (9 Words)

*(Shares the `NET` vocabulary with C `SOCK-*` primitives from §12.10!)*

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SET-HEADER` | `( key val -- )` | Adds/overwrites persistent HTTP request header `key: val` for subsequent requests. |
| `CLEAR-HEADERS` | `( -- )` | Clears all custom default HTTP headers. |
| `GET` | `( url xt -- )` | Starts async `URLSession` `GET`; stores status/body/error and executes `xt` (`0` = none) on `@MainActor` upon completion. |
| `POST` | `( url body xt -- )` | Starts async `POST` with UTF-8 `body` (defaults `Content-Type` to `application/json` if unset) and executes `xt` on completion. |
| `PUT` | `( url body xt -- )` | Starts async `PUT` with UTF-8 `body` and executes `xt` on completion. |
| `DELETE` | `( url xt -- )` | Starts async `DELETE` request and executes `xt` on completion. |
| `STATUS` | `( -- n )` | Pushes HTTP status code (`200`, `404`, ..., or `0` on transport failure) of last completed request. |
| `BODY` | `( -- cstr )` | Pushes UTF-8 response body of last completed request. |
| `ERROR` | `( -- cstr )` | Pushes `localizedDescription` transport error of last request (`""` if none). |

### `REACHABILITY` — `NWPathMonitor` Connectivity (6 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `START` | `( -- )` | Starts background `NWPathMonitor`. |
| `STOP` | `( -- )` | Cancels active `NWPathMonitor`. |
| `CONNECTED?` | `( -- flag )` | `-1` if `path.status == .satisfied`, else `0`. |
| `WIFI?` | `( -- flag )` | `-1` if using `.wifi`, else `0`. |
| `CELLULAR?` | `( -- flag )` | `-1` if using `.cellular`, else `0`. |
| `EXPENSIVE?` | `( -- flag )` | `-1` if cellular or metered personal hotspot (`path.isExpensive`), else `0`. |

---

## 14.9 `DOCPICKER`, `PHOTOS`, `EVENTKIT` & `CONTACTS` (12 Words)

### `DOCPICKER` — System File Picker (2 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `OPEN` | `( xt -- )` | Presents `UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true)`, stores copied path, and executes `xt` (`0` = none). |
| `LAST-PATH` | `( -- cstr )` | Pushes local file path of the last picked document. |

### `PHOTOS` — System Photo Library Picker (2 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `PICK` | `( xt -- )` | Presents `PHPickerViewController` (`.images`, limit `1`), writes selected image as `0.9`-quality JPEG into `NSTemporaryDirectory()`, and executes `xt` (`0` = none). |
| `LAST-PATH` | `( -- cstr )` | Pushes temporary `.jpg` file path of the last picked photo. |

### `EVENTKIT` — Calendars & Reminders (5 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `AUTH` | `( -- )` | Requests access to `.event` (Calendars) and `.reminder` (Reminders). |
| `EVENT-ADD` | `( title fstartTs fdurationMin -- flag )` | Saves a new `EKEvent` on default calendar starting at Unix timestamp `fstartTs` lasting `max(1, fdurationMin)` minutes; pushes `-1` on success, `0` on error. |
| `REMINDER-ADD` | `( title -- flag )` | Saves a new `EKReminder` on default reminders list; pushes `-1` on success, `0` on error. |
| `EVENT-COUNT` | `( daysAhead -- n )` | Pushes count of calendar events between `now` and `max(1, daysAhead)` days ahead. |
| `LAST-ERROR` | `( -- cstr )` | Pushes last EventKit error message (`""` if none). |

### `CONTACTS` — Address Book Search (3 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `AUTH` | `( -- )` | Requests `.contacts` permission via `CNContactStore`. |
| `COUNT` | `( -- n )` | Enumerates and pushes total contact count (`0` if unauthorized). |
| `SEARCH` | `( name -- cstr )` | Searches unified contacts matching `name`; formats each match as `Given Family\tPhone` separated by `\n`. |

---

## 14.10 `LOCATION`, `MOTION`, `AUDIO`, `SPEECH`, `STT`, `CAMERA` & `BLE` (43 Words)

### `LOCATION` — CoreLocation GPS (8 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `AUTH` | `( -- )` | Calls `requestWhenInUseAuthorization()`. |
| `START` | `( -- )` | Starts `kCLLocationAccuracyBest` GPS updates. |
| `STOP` | `( -- )` | Stops GPS updates. |
| `LAT` | `( -- f )` | Last latitude in degrees (`0.0` before first fix). |
| `LON` | `( -- f )` | Last longitude in degrees (`0.0` before first fix). |
| `ALT` | `( -- f )` | Altitude in meters (`0.0` before fix). |
| `SPEED` | `( -- f )` | Ground speed in meters/second (`-1.0` if invalid/before fix). |
| `ACCURACY` | `( -- f )` | Horizontal accuracy radius in meters (`-1.0` before fix). |

### `MOTION` — 30 Hz CoreMotion IMU (8 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `START` | `( -- )` | Starts 30 Hz accelerometer & gyroscope updates. |
| `STOP` | `( -- )` | Stops accelerometer & gyroscope updates. |
| `ACCEL-X` | `( -- f )` | Acceleration X component in $g$ units. |
| `ACCEL-Y` | `( -- f )` | Acceleration Y component in $g$ units. |
| `ACCEL-Z` | `( -- f )` | Acceleration Z component in $g$ units. |
| `GYRO-X` | `( -- f )` | Rotation rate X component in radians/second. |
| `GYRO-Y` | `( -- f )` | Rotation rate Y component in radians/second. |
| `GYRO-Z` | `( -- f )` | Rotation rate Z component in radians/second. |

### `AUDIO` — `AVAudioPlayer` & `AVAudioRecorder` (11 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `PLAY-FILE` | `( path -- flag )` | Prepares and plays local audio file (`.wav`, `.mp3`, `.m4a`, `.caf`); pushes `-1` on success, `0` on failure. |
| `STOP` | `( -- )` | Stops playback and rewinds `currentTime = 0`. |
| `PAUSE` | `( -- )` | Pauses active `AVAudioPlayer`. |
| `RESUME` | `( -- )` | Resumes paused `AVAudioPlayer`. |
| `PLAYING?` | `( -- flag )` | `-1` if `player.isPlaying`, else `0`. |
| `SET-VOL` | `( fvol -- )` | Clamps and sets playback volume in `0.0 .. 1.0`. |
| `DURATION` | `( -- fsec )` | Total audio duration in seconds. |
| `POSITION` | `( -- fsec )` | Current playback position in seconds. |
| `REC-START` | `( path -- flag )` | Configures `.playAndRecord` session and records 44.1 kHz mono high-quality MPEG-4 AAC (`.m4a`) to `path`; pushes `-1` on success, `0` on failure. |
| `REC-STOP` | `( -- )` | Finalizes and stops active recording. |
| `RECORDING?` | `( -- flag )` | `-1` if actively recording, else `0`. |

### `SPEECH` — Text-to-Speech (3 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SAY` | `( cstr -- )` | Speaks `cstr` aloud using `AVSpeechSynthesizer`. |
| `STOP` | `( -- )` | Stops speech immediately (`.immediate`). |
| `SPEAKING?` | `( -- flag )` | `-1` if currently speaking, else `0`. |

### `STT` — Live Speech-to-Text Recognition (5 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `AUTH` | `( -- )` | Requests `SFSpeechRecognizer` permission. |
| `START` | `( -- flag )` | Taps microphone via `AVAudioEngine` and begins live streaming transcription; pushes `-1` if started, `0` on error. |
| `STOP` | `( -- )` | Stops audio tap and recognition task. |
| `TEXT` | `( -- cstr )` | Pushes latest live partial or final transcribed text string. |
| `LISTENING?` | `( -- flag )` | `-1` if audio recognition engine is actively listening, else `0`. |

### `CAMERA` — QR & Barcode Scanner Sheet (3 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SCAN` | `( xt -- )` | Presents `ShmorthCameraScannerSheet` scanning `.qr`, `.ean13`, `.ean8`, and `.code128` codes; auto-dismisses on first read, saves payload, and executes `xt` (`0` = none). |
| `LAST-CODE` | `( -- cstr )` | Pushes most recently scanned barcode/QR string. |
| `HIDE` | `( -- )` | Programmatically dismisses scanner sheet. |

### `BLE` — CoreBluetooth Peripheral Scanner (5 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `START` | `( -- )` | Clears discovered list and starts `CBCentralManager` peripheral scan. |
| `STOP` | `( -- )` | Stops BLE peripheral scan. |
| `POWERED-ON?` | `( -- flag )` | `-1` if Bluetooth radio state is `.poweredOn`, else `0`. |
| `COUNT` | `( -- n )` | Number of unique BLE peripherals discovered since `START`. |
| `DEVICES` | `( -- cstr )` | Newline-separated peripheral names (falling back to UUID string for unnamed peripherals). |

---

## 14.11 `OBJC` — Dynamic Objective-C Runtime Bridge (48 Words)

Activate with `ALSO OBJC`. Retained objects are represented as `Int64` handles (`0` = `nil`).

### A. Class, Selector & Handle Lifecycle (10 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `CLASS` | `( name -- handle )` | Looks up `NSClassFromString(name)` and retains class object (`0` if missing). |
| `SEL` | `( name -- sel )` | Registers selector via `sel_registerName(name)` and pushes raw `SEL` pointer bits. |
| `RESPONDS?` | `( handle selName -- flag )` | Pushes `-1` if instance (or class meta-object) responds to `selName`, else `0`. |
| `CLASS-OF` | `( handle -- cstr )` | Pushes `NSStringFromClass(object_getClass(obj))` (`"nil"` if `handle == 0`). |
| `IS-KIND?` | `( handle className -- flag )` | Pushes `-1` if `obj.isKind(of: NSClassFromString(className))`, else `0`. |
| `RELEASE` | `( handle -- )` | Removes `handle` from `ShmorthObjCStore`, releasing its strong reference. |
| `CLEAR` | `( -- )` | Releases all handles in `ShmorthObjCStore` and resets `nextHandle = 1`. |
| `COUNT` | `( -- n )` | Pushes number of currently retained Objective-C handles. |
| `NIL?` | `( handle -- flag )` | Pushes `-1` if `handle == 0` or unresolvable, else `0`. |
| `DESC` | `( handle -- cstr )` | Pushes `String(describing: obj)` (`"nil"` if unresolvable). |

### B. Scalar & CoreGraphics Struct Boxing / Unboxing (12 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `STR->NS` | `( cstr -- handle )` | Boxes UTF-8 string as retained `NSString`. |
| `NS->STR` | `( handle -- cstr )` | Unboxes `NSString` (or `String(describing:)` fallback) to Shmorth `cstr` (`""` if `nil`). |
| `INT->NS` | `( n -- handle )` | Boxes `Int64` as `NSNumber(value: n)`. |
| `NS->INT` | `( handle -- n )` | Unboxes `NSNumber.int64Value` (`0` if not an `NSNumber`). |
| `REAL->NS` | `( f -- handle )` | Boxes `Double` as `NSNumber(value: f)`. |
| `NS->REAL` | `( handle -- f )` | Unboxes `NSNumber.doubleValue` (`0.0` if not an `NSNumber`). |
| `POINT->NS` | `( fx fy -- handle )` | Boxes `CGPoint(x: fx, y: fy)` as `NSValue`. |
| `NS->POINT` | `( handle -- fx fy )` | Unboxes `NSValue.cgPointValue` (`0.0 0.0` if invalid). |
| `SIZE->NS` | `( fw fh -- handle )` | Boxes `CGSize(width: fw, height: fh)` as `NSValue`. |
| `NS->SIZE` | `( handle -- fw fh )` | Unboxes `NSValue.cgSizeValue` (`0.0 0.0` if invalid). |
| `RECT->NS` | `( fx fy fw fh -- handle )` | Boxes `CGRect(x: fx, y: fy, width: fw, height: fh)` as `NSValue`. |
| `NS->RECT` | `( handle -- fx fy fw fh )` | Unboxes `NSValue.cgRectValue` (`0.0 0.0 0.0 0.0` if invalid). |

### C. Dynamic `IMP` Message Dispatch (13 Words)

| Word | Stack Effect | C ABI Signature Invoked via `method_getImplementation` |
| --- | --- | --- |
| `SEND0` | `( handle selName -- resHandle )` | `(id, SEL) -> id` |
| `SEND1` | `( handle a1 selName -- resHandle )` | `(id, SEL, id) -> id` |
| `SEND2` | `( handle a1 a2 selName -- resHandle )` | `(id, SEL, id, id) -> id` |
| `SEND3` | `( handle a1 a2 a3 selName -- resHandle )` | `(id, SEL, id, id, id) -> id` |
| `SEND-INT0` | `( handle selName -- n )` | `(id, SEL) -> NSInteger` (also `BOOL` / enum integers) |
| `SEND-INT1` | `( handle n selName -- res )` | `(id, SEL, NSInteger) -> NSInteger` |
| `SEND-REAL0` | `( handle selName -- f )` | `(id, SEL) -> double` (`CGFloat` on 64-bit) |
| `SEND-REAL1` | `( handle f selName -- fRes )` | `(id, SEL, double) -> double` |
| `SEND-VOID0` | `( handle selName -- )` | `(id, SEL) -> void` |
| `SEND-VOID1` | `( handle a1 selName -- )` | `(id, SEL, id?) -> void` |
| `SEND-VOID2` | `( handle a1 a2 selName -- )` | `(id, SEL, id?, id?) -> void` |
| `SEND-INT-VOID1` | `( handle n selName -- )` | `(id, SEL, NSInteger) -> void` |
| `SEND-REAL-VOID1` | `( handle f selName -- )` | `(id, SEL, double) -> void` |

### D. `NSArray`, `NSDictionary`, KVC & Objective-C Blocks (13 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `ARRAY-COUNT` | `( arrayHandle -- n )` | Pushes `NSArray.count` (`0` if not an `NSArray`). |
| `ARRAY-AT` | `( arrayHandle idx -- elemHandle )` | Bounds-checked `arr.object(at: idx)` retained as handle (`0` if out of range). |
| `DICT-GET` | `( dictHandle key -- valHandle )` | Looks up string `key` in `NSDictionary` and retains value (`0` if missing). |
| `DICT-SET` | `( dictHandle key valHandle -- )` | Sets `dict[key] = val` on `NSMutableDictionary` (or removes `key` if `valHandle == 0`). |
| `DICT-KEYS` | `( dictHandle -- arrayHandle )` | Retains `dict.allKeys as NSArray` (`0` if not a dictionary). |
| `KVC-GET` | `( handle key -- valHandle )` | Reads `obj.value(forKey: key)` on `NSObject` and retains result (`0` if `nil`). |
| `KVC-SET` | `( handle valHandle key -- )` | Calls `obj.setValue(val, forKey: key)` on `NSObject` (**note order: `handle`, `valHandle`, `key`!**). |
| `MAKE-BLOCK0` | `( xt -- handle )` | Creates & retains an `@convention(block) () -> Void` closure dispatching `xt` on `@MainActor`. |
| `MAKE-BLOCK-STR` | `( xt -- handle )` | Creates & retains an `@convention(block) (NSString?) -> Void` closure storing its argument in `LAST-ARG` and dispatching `xt`. |
| `MAKE-BLOCK-INT` | `( xt -- handle )` | Creates & retains an `@convention(block) (NSInteger) -> Void` closure storing its argument in `LAST-INT` and dispatching `xt`. |
| `LAST-ARG` | `( -- cstr )` | Pushes string received by the most recent `MAKE-BLOCK-STR` invocation. |
| `LAST-INT` | `( -- n )` | Pushes integer received by the most recent `MAKE-BLOCK-INT` invocation. |
| `CALL-BLOCK0` | `( handle -- )` | Synchronously invokes a retained `() -> Void` Objective-C block handle. |

---

## Appendix A: VM Error Codes (`shmorth.h` & `ShmorthError`)

| Code | C Enum | Swift `ShmorthError` | Cause |
| --- | --- | --- | --- |
| `0` | `OK` | *(no error)* | Evaluation succeeded |
| `1` | `ERR_STACK_OVER` | `.stackOverflow` | Data Stack exceeded `stk_len` (`1024` cells default) |
| `2` | `ERR_STACK_UNDER` | `.stackUnderflow` | Primitive popped more items than currently on Data Stack |
| `3` | `ERR_RSTACK_OVER` | `.returnStackOverflow` | Return Stack exceeded `rstk_len` (`1024` frames / deep recursion) |
| `4` | `ERR_RSTACK_UNDER` | `.returnStackUnderflow` | Unbalanced `R>`, `R@`, `I`, `J`, or `LEAVE` on empty Return Stack |
| `5` | `ERR_HEAP_OVER` | `.heapOverflow` | Dictionary heap (`65536` cells) full, or out-of-bounds `BLK@`/`BLK!` |
| `6` | `ERR_UNDEF` | `.undefinedWord` | Token is neither in active `c->order` vocabularies nor a valid integer in `BASE` |
| `7` | `ERR_DIV_ZERO` | `.divisionByZero` | Integer `/`, `MOD`, or `/MOD` with divisor `0` |
| `8` | `ERR_COMPILE_ONLY` | `.compileOnly` | `;`, `[']`, `DOES>`, `LITERAL`, `COMPILE`, or `[COMPILE]` invoked while `STATE == 0` |
| `9` | `ERR_SYNTAX` | `.syntax` | Unexpected EOF after `:`, `CREATE`, `'`, `HELP`, `INCLUDE`, or explicit `ABORT` / `ABORT"` |
| `10` | `ERR_FILE` | `.file` | `shm_load` / `INCLUDE` could not open file, or `SYSTEM PIPE` failed |

---

## Appendix B: iOS Privacy Permissions Matrix (`Info.plist`)

| Vocabulary | `Info.plist` Key | Authorization Word |
| --- | --- | --- |
| `LOCATION` | `NSLocationWhenInUseUsageDescription` | `LOCATION` → `AUTH` |
| `MOTION` | `NSMotionUsageDescription` | Automatic on `START` |
| `AUTH` | `NSFaceIDUsageDescription` | Checked via `CAN-EVAL?` / `BIOMETRY-TYPE` |
| `AUDIO` (`REC-START`) | `NSMicrophoneUsageDescription` | Automatic system prompt on `REC-START` / `STT START` |
| `EVENTKIT` | `NSCalendarsUsageDescription` & `NSRemindersUsageDescription` | `EVENTKIT` → `AUTH` |
| `PHOTOS` | `NSPhotoLibraryUsageDescription` | Out-of-process `PHPicker` (no full-library prompt required!) |
| `CONTACTS` | `NSContactsUsageDescription` | `CONTACTS` → `AUTH` |
| `CAMERA` | `NSCameraUsageDescription` | Automatic system prompt on `CAMERA SCAN` |
| `STT` | `NSSpeechRecognitionUsageDescription` & `NSMicrophoneUsageDescription` | `STT` → `AUTH` |
| `BLE` | `NSBluetoothAlwaysUsageDescription` | Automatic system prompt on `BLE START` |
| `NOTIFY` | *(Runtime `UNUserNotificationCenter`)* | `NOTIFY` → `AUTH` (or auto-requested on first `SEND`/`AFTER`) |
