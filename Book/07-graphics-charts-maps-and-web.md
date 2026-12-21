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
