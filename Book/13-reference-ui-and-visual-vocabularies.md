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
