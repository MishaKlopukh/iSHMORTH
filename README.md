# iSHMORTH

An interactive iOS, iPadOS, and Mac Catalyst IDE, REPL, and SwiftUI app canvas for **Shmorth**—a 64-bit stack-based threaded language implemented in C11 and loosely inspired by John Walker's ATLAST.

## Features

- **Code Editor & Live REPL**
  - Syntax-highlighted `.sth` editor with multi-file workspace management and starter examples (`StarterFiles/`)
  - Collapsible/expandable console drawer with a quick-token bar (`.`, `.S`, `DUP`, `DROP`, `SWAP`, `OVER`, `+`, `-`, `*`, `/`, `:`, `;`, `WORDS`)
  - Switchable Decimal (10) and Hexadecimal (16) number bases, `TRACE` execution debugging, stack clearing, and VM reset
- **Interactive SwiftUI Canvas (`UI` Vocabulary)**
  - Build native SwiftUI interfaces directly from Shmorth using `VSTACK`, `HSTACK`, `TEXT`, `HEADER`, `BUTTON`, `TOGGLE`, `SLIDER`, `FIELD`, `ICON` (SF Symbols), `SPACER`, and `DIVIDER`
  - Launch `.sth` scripts into a standalone Canvas window
- **Local Notifications (`NOTIFY`)**
  - Schedule immediate or delayed local notifications directly from Shmorth code
- **Built-in Dictionary & Guided Tutorials**
  - Searchable word dictionary displaying docstrings and stack effects, with one-tap insertion into the editor or REPL
  - 8 interactive tutorials (`Tutorials/`) covering basics, `CREATE`/`DOES>`, vocabularies, file I/O (`INCLUDE`), threads & async futures, SwiftUI Canvas, local notifications, and the complete language guide
- **Apple Ecosystem Integration**
  - **Shortcuts & App Intents:** Run Shmorth code snippets, execute `.sth` workspace files, or launch a `.sth` file directly into standalone Canvas mode
  - **Files & Quick Look:** Open `.sth` source files in place via the Files app (`com.justmisha.shmorth.source`) with a Quick Look preview extension supporting Light and Dark Mode syntax highlighting

## Project Structure

- `src/` — SwiftUI app, editor, REPL console, dictionary, tutorials viewer, UI/notification bridges, and App Intents
- `ShmorthKit/` & `CShmorthBridge/` — Swift wrapper and C bridge around the Shmorth VM (`Package.swift`)
- `shmorth/` — Core Shmorth C11 VM, modules, docs, and test suite
- `PreviewExtension/` — Quick Look preview extension for `.sth` files
- `StarterFiles/` — Built-in sample scripts (RPN calculator, tip splitter, unit converter, Pomodoro timer, math & UI demos)
- `Tutorials/` — Interactive markdown tutorials bundled in the app
- `project.yml` — XcodeGen project specification

## Requirements & Building

- **Platforms:** iOS 16.0+ / iPadOS 16.0+ / Mac Catalyst
- **Tools:** Xcode 16.0+, Swift 6.0

Open `iSHMORTH.xcodeproj` in Xcode and build the `iSHMORTH` scheme (which includes `ShmorthPreviewExtension`). If you modify `project.yml`, regenerate the project with [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```sh
xcodegen generate
```

## Copyright & License

This project is dedicated to the **public domain**.

To the extent possible under law, the author(s) have waived all copyright and related or neighboring rights to iSHMORTH. You may freely copy, modify, publish, use, compile, sell, or distribute this software, either in source code form or as a compiled binary, for any purpose, commercial or non-commercial, and by any means, without attribution or restriction.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE, AND NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS BE LIABLE FOR ANY CLAIM, DAMAGES, OR OTHER LIABILITY ARISING FROM THE USE OF THIS SOFTWARE.
