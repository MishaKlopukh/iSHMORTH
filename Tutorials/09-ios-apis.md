# iOS APIs & Complete App Bridges
> Device, storage, networking, sensors, 2D drawing, SwiftUI, and Objective-C runtime

iSHMORTH exposes **curated Swift/iOS vocabularies** alongside a **dynamic Objective-C runtime bridge (`OBJC`)** so you can build complete native iOS apps directly in Shmorth.

## Device, Haptics, Clipboard, Speech & App Info

Use `ALSO STRING` for `S" ..."` literals, `TYPE CR` to print returned C strings, and `F.` (from `ALSO FLOAT`) to print floating-point numbers:

```forth
ALSO STRING ALSO FLOAT

ALSO DEVICE
NAME TYPE CR
MODEL TYPE CR
OS-VERSION TYPE CR
BATTERY F. CR
PREVIOUS

ALSO HAPTIC
MEDIUM
SUCCESS
PREVIOUS

ALSO PASTEBOARD
S" hello clipboard" SET
GET TYPE CR
PREVIOUS

ALSO SPEECH
S" Hello from Shmorth" SAY
PREVIOUS

ALSO APP
VERSION TYPE CR
BUNDLE-ID TYPE CR
PREVIOUS

PREVIOUS PREVIOUS
```

## Persistent Storage: DEFAULTS, KEYCHAIN & SQLITE

Store settings in `UserDefaults`, secrets in the iOS `Keychain`, and relational tables in `SQLite`:

```forth
ALSO STRING

\ UserDefaults (settings)
ALSO DEFAULTS
S" theme" S" dark" SET-STR
S" theme" GET-STR TYPE CR
PREVIOUS

\ Keychain (secrets)
ALSO KEYCHAIN
S" api-token" S" secret-123" SET DROP
S" api-token" GET TYPE CR
S" api-token" DELETE DROP
PREVIOUS

\ SQLite (structured data)
ALSO SQLITE
S" :memory:" OPEN DROP
S" CREATE TABLE IF NOT EXISTS notes (id INTEGER PRIMARY KEY, body TEXT)" EXEC DROP
S" INSERT INTO notes (body) VALUES ('hi from sqlite')" EXEC DROP
S" SELECT id, body FROM notes" QUERY TYPE CR
CLOSE
PREVIOUS

PREVIOUS
```

## Async HTTPS Networking (NET) & Non-Blocking Timers (TIMER)

`NET` performs asynchronous `URLSession` requests and invokes an execution token (`xt`) on completion; `TIMER` schedules non-blocking main-thread `xt` callbacks:

```forth
ALSO STRING ALSO FLOAT

ALSO NET
: ON-FETCH ( -- )
    ." HTTP " STATUS . CR
    BODY TYPE CR ;
S" https://api.github.com/zen" ' ON-FETCH GET
PREVIOUS

ALSO TIMER
2 S>F :NONAME ." timer tick!" CR ; AFTER DROP
PREVIOUS

PREVIOUS PREVIOUS
```

## App Lifecycle & Deep Links (LIFECYCLE)

Register Shmorth execution tokens (`xt`, or `0` to clear) to run when the app enters the foreground, enters the background, or opens a custom URL:

```forth
ALSO STRING ALSO LIFECYCLE
:NONAME ." resumed" CR ; ON-FOREGROUND
:NONAME ." paused" CR ; ON-BACKGROUND
:NONAME ." url: " LAST-URL TYPE CR ; ON-OPEN-URL
PREVIOUS PREVIOUS
```

## Sensors & Audio (LOCATION, MOTION, AUDIO)

Read CoreLocation GPS coordinates, 30 Hz CoreMotion accelerometer/gyroscope axes, and play or record audio:

```forth
ALSO FLOAT

ALSO LOCATION
AUTH
START
LAT F. LON F. CR
PREVIOUS

ALSO MOTION
START
ACCEL-X F. ACCEL-Y F. ACCEL-Z F. CR
STOP
PREVIOUS

PREVIOUS
```

## 2D Vector Drawing (CANVAS)

Draw lines, stroked/filled rectangles, circles, and positioned text onto a dedicated 2D vector sheet:

```forth
ALSO STRING ALSO FLOAT ALSO CANVAS
CLEAR
S" Sketch" TITLE
20 S>F 20 S>F 180 S>F 100 S>F S" blue" FILL-RECT
110 S>F 70 S>F 40 S>F S" yellow" FILL-CIRCLE
30 S>F 140 S>F S" Hello Canvas" S" primary" 18 S>F TEXT
SHOW
PREVIOUS PREVIOUS PREVIOUS
```

## Multi-Screen SwiftUI, Charts, Maps & WebKit

Build tabbed and navigable interfaces with `UI`, or present interactive `CHART`, `MAP`, and `WEB` sheets:

```forth
ALSO STRING ALSO FLOAT ALSO CHART
CLEAR
S" Quarterly Sales" TITLE
S" Q1" 12 S>F BAR
S" Q2" 19 S>F BAR
S" Q3" 15 S>F BAR
SHOW
PREVIOUS PREVIOUS PREVIOUS
```

```forth
ALSO STRING ALSO FLOAT ALSO MAP
CLEAR
S" San Francisco" TITLE
S" 37.7749" STRREAL DROP S" -122.4194" STRREAL DROP S" 0.05" STRREAL DROP REGION
S" City Hall" S" 37.7793" STRREAL DROP S" -122.4193" STRREAL DROP PIN
SHOW
PREVIOUS PREVIOUS PREVIOUS
```

```forth
ALSO STRING ALSO WEB
S" Web Preview" TITLE
S" <h2>Hello from Shmorth WebKit</h2><p>Rendered in WKWebView.</p>" LOAD-HTML
SHOW
PREVIOUS PREVIOUS
```

## Dynamic Objective-C Runtime (OBJC)

Look up any Objective-C class, send selectors dynamically, inspect collections, and create Objective-C block callbacks backed by Shmorth execution tokens (`xt`):

```forth
ALSO STRING ALSO OBJC
S" UIDevice" CLASS
S" currentDevice" SEND0
S" name" SEND0
NS->STR TYPE CR

:NONAME ." block fired!" CR ; MAKE-BLOCK0
DUP CALL-BLOCK0
RELEASE
CLEAR
PREVIOUS PREVIOUS
```
