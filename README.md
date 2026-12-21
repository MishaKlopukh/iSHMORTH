# iSHMORTH

An interactive iOS, iPadOS, and Mac Catalyst IDE, REPL, teaching playground, and native SwiftUI app runtime for **Shmorth**—a 64-bit stack-based threaded language implemented in C11 and loosely inspired by John Walker's ATLAST.

## Read the Complete Book

Start with **[Programming Shmorth & iSHMORTH (`Book/README.md`)](Book/README.md)**—a complete 14-chapter book bundled both in the repository (`Book/`, including generated PDF and EPUB editions in `Book/build/`) and interactively inside the app's full-window **Book & Lab** center:

- **Part I — Learning Shmorth from Zero:** RPN & stack thinking, defining words, control flow, factoring, 3-tier memory (`FORTH` heap / `ARRAY` / bounds-checked `BLOCK`), C strings, bit-cast IEEE-754 floats, `CREATE`/`DOES>`, immediate metaprogramming, dynamic vocabularies, and idioms
- **Part II — The iSHMORTH IDE & Ecosystem:** Multi-file Explorer & tabs, live vocabulary-aware syntax highlighting, autocomplete, keyboard shortcuts, Console detents, error tracebacks & line jumping, Runtime/UI/OBJC Inspector, standalone windows, `ishmorth://` Home Screen app icons, Siri/Shortcuts App Intents, and Quick Look previews
- **Part III — Building Complete Native iOS Apps:** Declarative & reactive SwiftUI (`UI`), 2D vector drawing (`CANVAS`), Swift Charts (`CHART`), MapKit (`MAP`), WebKit (`WEB`), `DEFAULTS`/`KEYCHAIN`/`SQLITE`, async HTTPS (`NET`), hardware sensors (`LOCATION`, `MOTION`, `AUDIO`, `SPEECH`, `STT`, `CAMERA`, `BLE`, `EVENTKIT`, `CONTACTS`), the dynamic Objective-C runtime bridge (`OBJC`), and full app walkthroughs
- **Part IV — System Architecture & Internals:** C11 VM architecture (`shm_ctx`), indirect-threaded inner interpreter (`shm_docol`), compiled branch/loop layouts, zero-boilerplate Mach-O/ELF linker sections, the `shmucc` native object-file AOT compiler, and C11 / Swift 6 `ShmorthKit` embedding APIs
- **Part V — Complete Low-Level Word Encyclopedia:** Exhaustive specifications for every single word across all **45 vocabularies** (`575` words total)

## Key Features

- **Code Editor & Live REPL**
  - Responsive multi-folder workspace Explorer (split sidebar on iPad/Mac, overlay drawer on compact iPhone), multi-tab `.sth` editor with live dictionary-driven syntax highlighting, compact adaptive toolbar, autocomplete bar, Find & Replace, direct `"Shmorth Doc"` word lookup from selection or cursor, and full iPad/Mac hardware keyboard shortcuts
  - Collapsible/half/full-screen Console drawer with Live Stack Bar, quick-token bar, command history, and clickable `file:line` error tracebacks with automatic `ALSO <VOCAB>` hints
- **Full-Window Learning Center & Teaching Tools**
  - **Full-Window Book Reader:** Dedicated resizable two-column window on iPadOS & Mac Catalyst (and full-window reader on iPhone) to browse and search all 14 chapters with formatted tables, callouts, section outlines, and one-tap **Run**, **Step**, **Edit**, and **Copy** on every Shmorth snippet
  - **Visual Stack Lab:** Step forward, step backward, or auto-play any Shmorth program word-by-word while inspecting live stack cards (`Int64`, `0xHex`, `Float64`), next-word stack effects, and `INTERPRET`/`COMPILE` state transitions
  - **12 Auto-Graded Coding Challenges:** Hands-on exercises from RPN basics to `CREATE`/`DOES>`, `FLOAT`, and `VOCABULARY`
  - **Visual Dictionary & Runtime Inspector:** Visual before → after stack diagrams, parameter type legends, smart `ALSO <VOCAB>` insertion, live UI node tree, retained `OBJC` handle monitor, and multi-format stack X-ray
- **Full Native iOS & Objective-C App Runtime**
  - 73-word reactive SwiftUI `UI` engine (`VSTACK`, `HSTACK`, `ZSTACK`, `TABVIEW`, `NAV-LINK`, `FORM`, `LIST`, `MENU`, `SLIDER`, `STEPPER`, `PICKER`, `DATE-PICKER`, `COLOR-PICKER`, `GAUGE`, `PROGRESS`, `ALERT`, 16 view modifiers)
  - Dedicated `CANVAS` (2D vector graphics), `CHART` (Swift Charts), `MAP` (MapKit), and `WEB` (`WKWebView` + JS) sheets
  - Curated iOS vocabularies (`DEVICE`, `APP`, `LIFECYCLE`, `HAPTIC`, `PASTEBOARD`, `SHARE`, `URL`, `AUTH`, `NOTIFY`, `DEFAULTS`, `KEYCHAIN`, `SQLITE`, `TIMER`, `NET`, `REACHABILITY`, `DOCPICKER`, `PHOTOS`, `LOCATION`, `MOTION`, `AUDIO`, `SPEECH`, `STT`, `CAMERA`, `BLE`, `EVENTKIT`, `CONTACTS`) plus the 48-word dynamic Objective-C runtime bridge (`OBJC`)
- **Apple Ecosystem Integration**
  - Launch `.sth` scripts in standalone iPadOS/Mac windows or install one-tap Home Screen app icons via `ishmorth://run?file=<path>`
  - Siri & Apple Shortcuts App Intents (*Run Shmorth Code*, *Run Shmorth File*, *Launch Shmorth App*) and Light/Dark Quick Look `.sth` file previews

## Project Structure

- `Book/` — The complete 14-chapter *Programming Shmorth & iSHMORTH* book (bundled in-app)
- `Tutorials/` — Quick-start interactive markdown tutorials (`01`–`09`)
- `StarterFiles/` — 11 sample apps (`notes-app.sth`, `habit-tracker.sth`, `sensor-studio.sth`, `ios-dashboard.sth`, `rpn-calc.sth`, `tip-splitter.sth`, `unit-converter.sth`, `pomodoro.sth`, `api-smoke-test.sth`, `ui-demo.sth`, `math-demo.sth`)
- `src/` — SwiftUI IDE, editor, console, Book Reader, Stack Lab, Challenges, Dictionary, Inspector, iOS/UI/OBJC bridges, and App Intents
- `ShmorthKit/` & `CShmorthBridge/` — Swift 6 wrapper and C11 capture/registration bridge (`Package.swift`)
- `shmorth/` — Core C11 Shmorth VM, `shmucc` AOT object compiler, C/Shmorth modules, CLI docs, and test suite
- `PreviewExtension/` — Quick Look preview extension for `.sth` files
- `project.yml` — XcodeGen project specification

## Requirements & Building

- **Platforms:** iOS 16.0+ / iPadOS 16.0+ / Mac Catalyst
- **Tools:** Xcode 16.0+, Swift 6.0

Regenerate `iSHMORTH.xcodeproj` after modifying `project.yml` or adding new source folders with [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```sh
xcodegen generate
```

To build and test the standalone C11 CLI VM and module test suite:

```sh
make -C shmorth test
```

## Copyright & License

This project is dedicated to the **public domain**.

To the extent possible under law, the author(s) have waived all copyright and related or neighboring rights to iSHMORTH. You may freely copy, modify, publish, use, compile, sell, or distribute this software, either in source code form or as a compiled binary, for any purpose, commercial or non-commercial, and by any means, without attribution or restriction.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS BE LIABLE FOR ANY CLAIM, DAMAGES, OR OTHER LIABILITY ARISING FROM THE USE OF THIS SOFTWARE.
