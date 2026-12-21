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

> [!TIP]
> **Typo Radar:** Because every valid word in the VM highlights **Blue** (or **Purple**), an uncolored plain-text identifier is an instant visual warning that you either misspelled a word or haven't defined it yet! (Smart quotes, smart dashes, auto-capitalization, and autocorrect are also disabled automatically — and even if you paste curly quotes `“...”` from Safari or Notes, `ShmorthSession` normalizes them to straight ASCII quotes `"` before evaluation!)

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
