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
| `ON-FOREGROUND` | `( action -- )` | Registers Shmorth `action` evaluated whenever `scenePhase` becomes `.active`. |
| `ON-BACKGROUND` | `( action -- )` | Registers Shmorth `action` evaluated whenever `scenePhase` becomes `.background`. |
| `ON-OPEN-URL` | `( action -- )` | Registers Shmorth `action` evaluated when app opens any non-`ishmorth://run` URL. |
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
| `AFTER` | `( fsec action -- id )` | Schedules one-shot `Timer` (`max(0.01, fsec)` sec) invoking `action` on `@MainActor`; pushes timer `id`. |
| `EVERY` | `( fsec action -- id )` | Schedules repeating `Timer` (`max(0.01, fsec)` sec) invoking `action` on `@MainActor`; pushes timer `id`. |
| `CANCEL` | `( id -- )` | Invalidates and removes timer `id`. |
| `CANCEL-ALL` | `( -- )` | Invalidates and clears all scheduled timers. |
| `COUNT` | `( -- n )` | Pushes count of currently active scheduled timers. |

### `NET` — Asynchronous `URLSession` HTTPS Client (9 Words)

*(Shares the `NET` vocabulary with C `SOCK-*` primitives from §12.10!)*

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `SET-HEADER` | `( key val -- )` | Adds/overwrites persistent HTTP request header `key: val` for subsequent requests. |
| `CLEAR-HEADERS` | `( -- )` | Clears all custom default HTTP headers. |
| `GET` | `( url callbackAction -- )` | Starts async `URLSession` `GET`; stores status/body/error and evaluates `callbackAction` on `@MainActor` upon completion. |
| `POST` | `( url body callbackAction -- )` | Starts async `POST` with UTF-8 `body` (defaults `Content-Type` to `application/json` if unset). |
| `PUT` | `( url body callbackAction -- )` | Starts async `PUT` with UTF-8 `body`. |
| `DELETE` | `( url callbackAction -- )` | Starts async `DELETE` request. |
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
| `OPEN` | `( callbackAction -- )` | Presents `UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true)`, stores copied path, and evaluates `callbackAction`. |
| `LAST-PATH` | `( -- cstr )` | Pushes local file path of the last picked document. |

### `PHOTOS` — System Photo Library Picker (2 Words)

| Word | Stack Effect | Low-Level Semantics |
| --- | --- | --- |
| `PICK` | `( callbackAction -- )` | Presents `PHPickerViewController` (`.images`, limit `1`), writes selected image as `0.9`-quality JPEG into `NSTemporaryDirectory()`, and evaluates `callbackAction`. |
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
| `SCAN` | `( callbackAction -- )` | Presents `ShmorthCameraScannerSheet` scanning `.qr`, `.ean13`, `.ean8`, and `.code128` codes; auto-dismisses on first read, saves payload, and evaluates `callbackAction`. |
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
| `MAKE-BLOCK0` | `( action -- handle )` | Creates & retains an `@convention(block) () -> Void` closure dispatching `action` on `@MainActor`. |
| `MAKE-BLOCK-STR` | `( action -- handle )` | Creates & retains an `@convention(block) (NSString?) -> Void` closure storing its argument in `LAST-ARG` and dispatching `action`. |
| `MAKE-BLOCK-INT` | `( action -- handle )` | Creates & retains an `@convention(block) (NSInteger) -> Void` closure storing its argument in `LAST-INT` and dispatching `action`. |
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
