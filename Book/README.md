# Programming Shmorth & iSHMORTH
> The Complete Guide & Reference Manual — From Stack Fundamentals to Native iOS Apps & VM Internals

Welcome to **Programming Shmorth & iSHMORTH**. This book is both a zero-to-hero textbook for complete newcomers to stack-based programming and an exhaustive technical reference covering every single word, library, editor capability, debugging tool, iOS bridge, Objective-C runtime facility, and C11 virtual machine detail in the Shmorth ecosystem.

> [!TIP]
> **Reading Inside iSHMORTH:** Click or tap the **Book & Lab** button (graduation cap icon) in the top toolbar to open the full-window Learning Center (a dedicated resizable multi-column window on iPadOS & Mac Catalyst, or a full-window reader on iPhone) where you can search across the entire book, tap **Run** or **Edit** on any code snippet, step through expressions word-by-word in **Stack Lab**, and practice with auto-graded **Challenges**.

---

## How to Read This Book

Depending on your background, choose the reading path that fits your goals:

| Reader Profile | Recommended Reading Path |
| --- | --- |
| **Complete Beginner ("Noob to App Builder")** | Start at **Chapter 1** and read straight through **Chapter 9**, trying every snippet in the Console or **Stack Lab** and solving the interactive **Challenges**. |
| **Forth / Postfix Veteran** | Skim **Chapters 3–4** for Shmorth's C-string ring buffer, bit-cast 64-bit floats, and dynamic search-order stack; then dive into **Chapters 5–11**. |
| **iOS App Creator** | Read **Chapters 1–3** for stack fluency, **Chapter 5** for the IDE & Home Screen app launcher, and **Chapters 6–9** to build multi-screen SwiftUI, SQLite, sensor, and Objective-C powered apps. |
| **Systems / Compiler / VM Engineer** | Jump to **Chapters 10–11** for indirect-threaded code, zero-boilerplate Mach-O/ELF linker sections, the `shmucc` native object compiler, and the C11 / Swift 6 FFI bridges. |
| **Daily Reference Lookup** | Use **Chapters 12–14** (or the in-app **Dictionary**) for low-level specifications and examples of all **570 words** across **45 vocabularies**. |

---

## Complete Table of Contents

### Part I — Learning Shmorth from Zero
1. **[Chapter 1: Welcome to Shmorth & Thinking in Stacks](01-welcome-and-stack-thinking.md)**
   - Reverse Polish Notation (RPN), the 64-bit Data Stack, reading `( before -- after )` stack-effect diagrams, core stack gymnastics (`DUP`, `SWAP`, `OVER`, `ROT`, `2DUP`, `PICK`, `ROLL`), console output, number bases (`DECIMAL`/`HEX`), and `-1`/`0` boolean flags.
2. **[Chapter 2: Defining Words, Control Flow & Factoring](02-words-control-flow-and-factoring.md)**
   - Colon definitions (`:` ... `;`), comments (`\` and `( ... )`), first-class docstrings (`DOC"`, `HELP`), arithmetic & bitwise logic, conditionals (`IF`/`ELSE`/`THEN`), loops (`BEGIN`/`UNTIL`, `WHILE`/`REPEAT`, `DO`/`?DO`/`LOOP`/`+LOOP`), return-stack scratch storage (`>R`/`R>`/`R@`), `ABORT"`, and factoring idioms.
3. **[Chapter 3: Memory, Strings, Floating-Point & Files](03-memory-strings-floats-and-files.md)**
   - Variables, constants, cell & byte addressing (`@`, `!`, `+!`, `C@`, `C!`), the dictionary heap (`HERE`, `ALLOT`, `,`) vs `ARRAY` (`ALLOC`/`FREE`) vs bounds-checked `BLOCK` (`BLK@`/`BLK!`), C strings & ring-buffer lifetimes (`STRING`), bit-cast IEEE-754 doubles (`FLOAT`), and multi-file workspaces (`FILEIO` & `INCLUDE`).
4. **[Chapter 4: Custom Defining Words, Metaprogramming, Vocabularies & Idioms](04-metaprogramming-vocabularies-and-idioms.md)**
   - `CREATE` and `DOES>`, execution tokens & anonymous definitions (`'`, `[']`, `:NONAME`, `EXECUTE`), immediate words & compile-time execution (`[`, `]`, `IMMEDIATE`, `LITERAL`, `COMPILE`), dictionary reflection (`LATEST`, `>BODY`, `>NAME`, `>DOC`, `>FLAGS`), dynamic vocabularies (`VOCABULARY`, `ALSO`, `PREVIOUS`, `ONLY`, `DEFINITIONS`, `ORDER`), and production Shmorth idioms.

### Part II — The iSHMORTH IDE, Editor, Debugging & Apple Ecosystem
5. **[Chapter 5: Mastering the iSHMORTH IDE, Editor, Inspector & Debugger](05-ide-editor-and-debugging.md)**
   - Multi-file Explorer & tabs, live vocabulary-aware syntax highlighting, autocomplete, Find & Replace, full hardware keyboard shortcuts table, Console detents & Live Stack Bar, Dictionary, Stack Lab, clickable error tracebacks, Runtime/UI/OBJC Inspector, standalone windows, Home Screen app icons (`ishmorth://`), Apple Shortcuts / Siri App Intents, and Quick Look previews.

### Part III — Building Complete Native iOS Apps in Shmorth
6. **[Chapter 6: Declarative & Reactive Native UIs (`UI` Vocabulary)](06-building-swiftui-apps.md)**
   - Node IDs, the container stack (`VSTACK`, `HSTACK`, `ZSTACK`, `SCROLL`, `FORM`, `LIST`, `TABVIEW`, `NAV-LINK`, `MENU`, `SECTION`, `DISCLOSURE`, `END`), interactive controls, reading & mutating live widget state (`GET-*` / `SET-*`), alerts, colors, shapes, and view modifiers.
7. **[Chapter 7: 2D Vector Graphics (`CANVAS`), Charts (`CHART`), Maps (`MAP`) & WebViews (`WEB`)](07-graphics-charts-maps-and-web.md)**
   - Immediate-style 2D vector drawing & procedural animation, bar & line charts with Swift Charts, interactive MapKit pins & regions, and embedded `WKWebView` HTML/JavaScript evaluation.
8. **[Chapter 8: Storage, Networking, Timers, Concurrency, Sensors & Hardware](08-persistence-networking-and-hardware.md)**
   - `DEFAULTS`, `KEYCHAIN`, and embedded `SQLITE`; async HTTPS (`NET`) & `REACHABILITY`; main-thread `TIMER` callbacks vs background `THREADS` & `ASYNC` futures; `DEVICE`, `APP`, `LIFECYCLE`, `HAPTIC`, `PASTEBOARD`, `SHARE`, `URL`, `AUTH`, `NOTIFY`, `LOCATION`, `MOTION`, `AUDIO`, `SPEECH`, `STT`, `CAMERA`, `BLE`, `PHOTOS`, `DOCPICKER`, `EVENTKIT`, and `CONTACTS`.
9. **[Chapter 9: Dynamic Objective-C Runtime (`OBJC`) & Complete App Walkthroughs](09-objc-runtime-and-complete-apps.md)**
   - Calling arbitrary UIKit/Foundation classes at runtime, handle memory management, boxing/unboxing scalars & CoreGraphics structs, `NSArray`/`NSDictionary`/KVC, `@convention(block)` callback trampolines, and three end-to-end complete app architecture walkthroughs.

### Part IV — System Architecture, VM Internals & Extending Shmorth
10. **[Chapter 10: System Architecture, VM Internals & the `shmucc` AOT Compiler](10-vm-architecture-and-internals.md)**
    - `shm_ctx` memory architecture, indirect-threaded inner interpreter (`shm_docol`), compiled control-flow cell layouts, zero-boilerplate Mach-O/ELF linker sections, the `shmucc` object-file compiler & two-pass loader, and the `CShmorthBridge` / `ShmorthKit` / `@MainActor` SwiftUI host architecture.
11. **[Chapter 11: Extending & Embedding Shmorth (C11, Swift & Shmorth Modules)](11-extending-and-embedding.md)**
    - Complete `shmorth.h` C API & primitive macro reference, `CShmorthBridge` & `ShmorthKit` Swift 6 API reference, and step-by-step guides to writing `.sth` modules, C linker-section modules, FFI word tables, and SwiftUI iOS bridges.

### Part V — Complete Low-Level Word & API Reference Encyclopedia
12. **[Chapter 12: Word Reference — Core (`FORTH`) & Standard C/Shmorth Modules](12-reference-core-and-std-modules.md)**
    - Complete low-level dictionary entries for `FORTH` (130 words), `VOCABULARY`, `USER`, `CONIO`, `FILEIO`, `FLOAT`, `STRING`, `ARRAY`, `BLOCK`, `DEBUG`, `DECOMP`, `THREADS`, `ASYNC`, `TIMER` (C), `RAND`, `REGEX`, `NET` (C), `HTTP`, `JSON`, `SYSTEM` (CLI), and `DL` (CLI).
13. **[Chapter 13: Word Reference — `UI`, `CANVAS`, `CHART`, `MAP` & `WEB`](13-reference-ui-and-visual-vocabularies.md)**
    - Complete low-level dictionary entries for all 73 `UI` words, 10 `CANVAS` words, 6 `CHART` words, 6 `MAP` words, and 7 `WEB` words, plus color & shape specifications.
14. **[Chapter 14: Word Reference — iOS System, Storage, Sensors, Hardware & `OBJC`](14-reference-ios-and-objc-vocabularies.md)**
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
