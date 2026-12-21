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

> [!NOTE]
> **Parsing JSON Responses:** In the CLI `shmorth` binary, `shm_json` (`JSON` vocabulary, compiled AOT from `shmorth/src/shmodules/json.sth`) provides `JSON-GET ( json key buf max -- flag )`. On iOS, you can copy or `INCLUDE` those same pure-Shmorth definitions from `json.sth` (or use `OBJC` with `NSJSONSerialization`!) to extract JSON fields cleanly.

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

> [!CAUTION]
> **Crucial Architecture Rule for `SPAWN` and `ASYNC`:**
> Look at `threads.c` and `async.c`: each background thread creates a **fresh child `shm_ctx`** (`shm_new(&c->cfg)`) with only `shm_core` stacks initialized, executes your `xt` (`word *`), pops the top cell of the child stack as its return value on `JOIN` / `AWAIT`, and destroys the child `shm_ctx`!
> - **DO** use `SPAWN` and `ASYNC` for pure computational colon words (core arithmetic, loops, pointers to shared `VARIABLE`/`ALLOC`/`BLOCK` memory protected by `LOCK`/`UNLOCK`).
> - **DO NOT** call `@MainActor` iOS/SwiftUI bridge words (`UI`, `SQLITE`, `DEVICE`, `OBJC`, etc.) from inside a background `SPAWN` or `ASYNC` thread — keep all iOS bridge calls on the main VM!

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
