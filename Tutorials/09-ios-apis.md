# 09 — iOS APIs & Complete App Bridges

iSHMORTH exposes both **curated Swift/iOS vocabularies** and a **dynamic Objective-C runtime bridge (`OBJC`)** so you can build full iOS apps directly in Shmorth.

---

## 1. Device, Haptics, Clipboard, Speech, URL, App

```forth
ALSO DEVICE
DEVICE NAME .
DEVICE MODEL .
DEVICE OS-VERSION .
DEVICE BATTERY .

ALSO HAPTIC
HAPTIC MEDIUM
HAPTIC SUCCESS

ALSO PASTEBOARD
"hello clipboard" PASTEBOARD SET
PASTEBOARD GET .

ALSO SPEECH
"Hello from Shmorth" SPEECH SAY

ALSO URL
"https://example.com" URL OPEN DROP

ALSO APP
APP VERSION .
APP BUNDLE-ID .
```

## 2. Persistent Storage: `DEFAULTS`, `KEYCHAIN`, `SQLITE`

```forth
\ UserDefaults (settings)
ALSO DEFAULTS
"theme" "dark" DEFAULTS SET-STR
"theme" DEFAULTS GET-STR .

\ Keychain (secrets)
ALSO KEYCHAIN
"api-token" "secret-123" KEYCHAIN SET DROP
"api-token" KEYCHAIN GET .

\ SQLite (structured data)
ALSO SQLITE
"app.db" SQLITE OPEN DROP
"CREATE TABLE IF NOT EXISTS notes (id INTEGER PRIMARY KEY, body TEXT)" SQLITE EXEC DROP
"INSERT INTO notes (body) VALUES ('hi')" SQLITE EXEC DROP
"SELECT id, body FROM notes" SQLITE QUERY .
SQLITE CLOSE
```

## 3. Networking (`NET`) & Timers (`TIMER`)

```forth
ALSO NET
: ON-FETCH  NET STATUS .  NET BODY . ;
"https://api.github.com/zen" "ON-FETCH" NET GET

ALSO TIMER
2.0 "\"tick\" ." TIMER AFTER DROP
```

## 4. Lifecycle & Deep Links (`LIFECYCLE`)

```forth
ALSO LIFECYCLE
"\"resumed\" ." LIFECYCLE ON-FOREGROUND
"\"paused\" ." LIFECYCLE ON-BACKGROUND
"\"url: \" LIFECYCLE LAST-URL + ." LIFECYCLE ON-OPEN-URL
```

## 5. Sensors & Media (`LOCATION`, `MOTION`, `AUDIO`)

```forth
ALSO LOCATION
LOCATION AUTH
LOCATION START
LOCATION LAT .  LOCATION LON .

ALSO MOTION
MOTION START
MOTION ACCEL-X .  MOTION ACCEL-Y .  MOTION ACCEL-Z .

ALSO AUDIO
"sound.wav" AUDIO PLAY-FILE DROP
AUDIO STOP
```

## 6. 2D Vector Drawing (`CANVAS`)

```forth
ALSO CANVAS
CANVAS CLEAR
"Sketch" CANVAS TITLE
20.0 20.0 180.0 100.0 "blue" CANVAS FILL-RECT
110.0 70.0 40.0 "yellow" CANVAS FILL-CIRCLE
30.0 140.0 "Hello Canvas" "primary" 18.0 CANVAS TEXT
CANVAS SHOW
```

## 7. Expanded SwiftUI (`UI`)

New containers, controls, and modifiers:
- **Containers** (closed with `END`): `ZSTACK`, `SCROLL`, `SECTION`, `DISCLOSURE`
- **Controls**: `SECURE-FIELD`, `TEXT-EDITOR`, `STEPPER`, `PICKER`, `DATE-PICKER`, `PROGRESS`, `SPINNER`, `LINK`, `LABEL`, `SHAPE`, `ALERT`
- **State**: `GET-INT`, `SET-INT`, `GET-DATE`, `SET-DATE`, `GET-PROGRESS`, `SET-PROGRESS`, `SET-FLAG`, `SET-VAL`, `REMOVE-NODE`
- **Modifiers**: `SET-FG`, `SET-BG`, `SET-PAD`, `SET-RADIUS`, `SET-OPACITY`, `SET-FRAME`, `SET-FONT-SIZE`, `SET-BOLD`, `SET-HIDDEN`, `SET-DISABLED`, `SET-BORDER`, `SET-SHADOW`, `SET-ROTATE`, `SET-SCALE`, `SET-OFFSET`

## 8. Dynamic Objective-C Runtime (`OBJC`)

Call any Objective-C class or method at runtime:

```forth
ALSO OBJC
"UIDevice" OBJC CLASS
"currentDevice" OBJC SEND0
"name" OBJC SEND0
OBJC NS->STR .
```

Collection helpers: `ARRAY-COUNT`, `ARRAY-AT`, `DICT-GET`, `DICT-SET`, `DICT-KEYS`.
Dispatch words: `SEND0`, `SEND1`, `SEND2`, `SEND-INT0`, `SEND-INT1`, `SEND-REAL0`, `SEND-REAL1`, `SEND-VOID0`, `SEND-VOID1`, `SEND-VOID2`, `SEND-INT-VOID1`, `SEND-REAL-VOID1`.
KVC: `KVC-GET`, `KVC-SET`.

---

## 9. System, Web, Contacts, Maps & Charts

```forth
\ Network reachability (NWPathMonitor)
ALSO REACHABILITY
REACHABILITY START
REACHABILITY CONNECTED? .  REACHABILITY WIFI? .

\ Document picker
ALSO DOCPICKER
"DOCPICKER LAST-PATH ." DOCPICKER OPEN

\ Photos picker
ALSO PHOTOS
"PHOTOS LAST-PATH ." PHOTOS PICK

\ Calendar & Reminders (EventKit)
ALSO EVENTKIT
EVENTKIT AUTH
"Buy milk" EVENTKIT REMINDER-ADD DROP
7 EVENTKIT EVENT-COUNT .

\ Contacts
ALSO CONTACTS
CONTACTS AUTH
CONTACTS COUNT .

\ MapKit sheet
ALSO MAP
MAP CLEAR
"SF" MAP TITLE
37.7749 -122.4194 0.05 MAP REGION
"City Hall" 37.7793 -122.4193 MAP PIN
MAP SHOW

\ Swift Charts sheet
ALSO CHART
CHART CLEAR
"Sales" CHART TITLE
"Q1" 12.0 CHART BAR
"Q2" 19.0 CHART BAR
"Q3" 15.0 CHART LINE
CHART SHOW

\ WebKit sheet (WKWebView)
ALSO WEB
"Docs" WEB TITLE
"<h1>Hello from Shmorth WebKit</h1>" WEB LOAD-HTML
WEB SHOW
```

`OBJC` also supports `NSValue` struct boxing: `POINT->NS`, `NS->POINT`, `SIZE->NS`, `NS->SIZE`, `RECT->NS`, `NS->RECT`.

---

## 10. Hardware, Multi-Screen UI & Block Callbacks

```forth
\ Camera QR / Barcode scanner
ALSO CAMERA
"CAMERA LAST-CODE ." CAMERA SCAN

\ Speech-to-Text (STT)
ALSO STT
STT AUTH
STT START DROP
STT TEXT .
STT STOP

\ Bluetooth LE (BLE)
ALSO BLE
BLE START
BLE COUNT .
BLE DEVICES .

\ SwiftUI Multi-Screen & Pickers
ALSO UI
UI TABVIEW
  UI VSTACK
    "Home" UI HEADER DROP
    "Open Details" UI NAV-LINK
      "Detail Screen" UI TEXT DROP
    UI END
  UI END
  UI VSTACK
    "Settings" UI HEADER DROP
    "Accent" "#007AFF" "" UI COLOR-PICKER DROP
    "More" UI MENU
      "Ping" "ALSO HAPTIC HAPTIC LIGHT" UI BUTTON DROP
    UI END
  UI END
UI END
"Tap Me" UI TEXT
DUP "\"tapped!\" ." UI TAP-ACTION
DROP

\ Objective-C Block Callbacks
ALSO OBJC
"\"block fired!\" ." OBJC MAKE-BLOCK0
DUP OBJC CALL-BLOCK0
OBJC RELEASE
```
