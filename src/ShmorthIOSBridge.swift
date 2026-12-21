import AVFoundation
import Foundation
import LocalAuthentication
import Shmorth
import UIKit

@MainActor
private final class ShmorthSpeechManager {
    static let shared = ShmorthSpeechManager()
    let synthesizer = AVSpeechSynthesizer()

    func speak(_ text: String, rate: Float = AVSpeechUtteranceDefaultSpeechRate) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.rate = max(AVSpeechUtteranceMinimumSpeechRate, min(AVSpeechUtteranceMaximumSpeechRate, rate))
        synthesizer.speak(utterance)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }
}

private func makeIOSVocabulary(_ name: String, doc: String, on vm: ShmorthVM) -> ShmorthVocab? {
    let savedCurrent = vm.rawContext.pointee.current
    vm.rawContext.pointee.current = nil
    let vocabVoc = vm.vocab(named: "VOCABULARY")
    vm.rawContext.pointee.current = vocabVoc?.raw ?? savedCurrent
    let vocabOpt = vm.vocab(named: name)
    if let head = vocabVoc?.raw.pointee.head, head.pointee.doc == nil {
        head.pointee.doc = UnsafePointer(strdup(doc))
    }
    vm.rawContext.pointee.current = savedCurrent
    return vocabOpt
}

@MainActor
func registerShmorthIOSPrimitives(on vm: ShmorthVM) {
    registerDeviceVocabulary(on: vm)
    registerHapticVocabulary(on: vm)
    registerPasteboardVocabulary(on: vm)
    registerDefaultsVocabulary(on: vm)
    registerSpeechVocabulary(on: vm)
    registerURLVocabulary(on: vm)
    registerAppVocabulary(on: vm)
    registerAuthVocabulary(on: vm)
    registerShareVocabulary(on: vm)
}

// MARK: - DEVICE

@MainActor
private func registerDeviceVocabulary(on vm: ShmorthVM) {
    guard let dev = makeIOSVocabulary("DEVICE", doc: "( -- ) Device info, screen, battery, and system state", on: vm) else { return }

    vm.define("NAME", doc: "( -- cstr ) Device name", in: dev) { vm in
        let val = MainActor.assumeIsolated { UIDevice.current.name }
        try vm.push(string: val)
    }

    vm.define("MODEL", doc: "( -- cstr ) Device model (e.g. iPhone, iPad)", in: dev) { vm in
        let val = MainActor.assumeIsolated { UIDevice.current.model }
        try vm.push(string: val)
    }

    vm.define("OS-NAME", doc: "( -- cstr ) Operating system name", in: dev) { vm in
        let val = MainActor.assumeIsolated { UIDevice.current.systemName }
        try vm.push(string: val)
    }

    vm.define("OS-VERSION", doc: "( -- cstr ) Operating system version", in: dev) { vm in
        let val = MainActor.assumeIsolated { UIDevice.current.systemVersion }
        try vm.push(string: val)
    }

    vm.define("UUID", doc: "( -- cstr ) Vendor identifier UUID string", in: dev) { vm in
        let val = MainActor.assumeIsolated { UIDevice.current.identifierForVendor?.uuidString ?? "" }
        try vm.push(string: val)
    }

    vm.define("BATTERY", doc: "( -- f ) Battery level 0.0..1.0 (-1.0 if unknown)", in: dev) { vm in
        let level = MainActor.assumeIsolated { () -> Double in
            UIDevice.current.isBatteryMonitoringEnabled = true
            return Double(UIDevice.current.batteryLevel)
        }
        try vm.push(real: level)
    }

    vm.define("BATTERY-STATE", doc: "( -- n ) 0=unknown 1=unplugged 2=charging 3=full", in: dev) { vm in
        let state = MainActor.assumeIsolated { () -> Int64 in
            UIDevice.current.isBatteryMonitoringEnabled = true
            return Int64(UIDevice.current.batteryState.rawValue)
        }
        try vm.push(state)
    }

    vm.define("LOW-POWER?", doc: "( -- flag ) Return -1 if Low Power Mode is enabled", in: dev) { vm in
        try vm.push(ProcessInfo.processInfo.isLowPowerModeEnabled ? -1 : 0)
    }

    vm.define("CPUS", doc: "( -- n ) Active processor count", in: dev) { vm in
        try vm.push(Int64(ProcessInfo.processInfo.activeProcessorCount))
    }

    vm.define("MEMORY", doc: "( -- bytes ) Physical memory in bytes", in: dev) { vm in
        try vm.push(Int64(bitPattern: ProcessInfo.processInfo.physicalMemory))
    }

    vm.define("SCREEN-W", doc: "( -- f ) Main screen width in points", in: dev) { vm in
        let w = MainActor.assumeIsolated { Double(UIScreen.main.bounds.width) }
        try vm.push(real: w)
    }

    vm.define("SCREEN-H", doc: "( -- f ) Main screen height in points", in: dev) { vm in
        let h = MainActor.assumeIsolated { Double(UIScreen.main.bounds.height) }
        try vm.push(real: h)
    }

    vm.define("SCREEN-SCALE", doc: "( -- f ) Main screen scale factor", in: dev) { vm in
        let s = MainActor.assumeIsolated { Double(UIScreen.main.scale) }
        try vm.push(real: s)
    }
}

// MARK: - HAPTIC

@MainActor
private func registerHapticVocabulary(on vm: ShmorthVM) {
    guard let haptic = makeIOSVocabulary("HAPTIC", doc: "( -- ) Tactile feedback generators", on: vm) else { return }

    vm.define("LIGHT", doc: "( -- ) Light impact haptic", in: haptic) { _ in
        MainActor.assumeIsolated { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    }

    vm.define("MEDIUM", doc: "( -- ) Medium impact haptic", in: haptic) { _ in
        MainActor.assumeIsolated { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    }

    vm.define("HEAVY", doc: "( -- ) Heavy impact haptic", in: haptic) { _ in
        MainActor.assumeIsolated { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
    }

    vm.define("SOFT", doc: "( -- ) Soft impact haptic", in: haptic) { _ in
        MainActor.assumeIsolated { UIImpactFeedbackGenerator(style: .soft).impactOccurred() }
    }

    vm.define("RIGID", doc: "( -- ) Rigid impact haptic", in: haptic) { _ in
        MainActor.assumeIsolated { UIImpactFeedbackGenerator(style: .rigid).impactOccurred() }
    }

    vm.define("SUCCESS", doc: "( -- ) Success notification haptic", in: haptic) { _ in
        MainActor.assumeIsolated { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    }

    vm.define("WARNING", doc: "( -- ) Warning notification haptic", in: haptic) { _ in
        MainActor.assumeIsolated { UINotificationFeedbackGenerator().notificationOccurred(.warning) }
    }

    vm.define("ERROR", doc: "( -- ) Error notification haptic", in: haptic) { _ in
        MainActor.assumeIsolated { UINotificationFeedbackGenerator().notificationOccurred(.error) }
    }

    vm.define("SELECT", doc: "( -- ) Selection changed haptic", in: haptic) { _ in
        MainActor.assumeIsolated { UISelectionFeedbackGenerator().selectionChanged() }
    }
}

// MARK: - PASTEBOARD

@MainActor
private func registerPasteboardVocabulary(on vm: ShmorthVM) {
    guard let pb = makeIOSVocabulary("PASTEBOARD", doc: "( -- ) System clipboard access", on: vm) else { return }

    vm.define("GET", doc: "( -- cstr ) Read string from system pasteboard", in: pb) { vm in
        let val = MainActor.assumeIsolated { UIPasteboard.general.string ?? "" }
        try vm.push(string: val)
    }

    vm.define("SET", doc: "( cstr -- ) Copy string to system pasteboard", in: pb) { vm in
        let val = try vm.popString()
        MainActor.assumeIsolated { UIPasteboard.general.string = val }
    }

    vm.define("HAS-STR?", doc: "( -- flag ) Return -1 if pasteboard contains text", in: pb) { vm in
        let has = MainActor.assumeIsolated { UIPasteboard.general.hasStrings }
        try vm.push(has ? -1 : 0)
    }

    vm.define("CLEAR", doc: "( -- ) Clear system pasteboard", in: pb) { _ in
        MainActor.assumeIsolated { UIPasteboard.general.items = [] }
    }
}

// MARK: - DEFAULTS

@MainActor
private func registerDefaultsVocabulary(on vm: ShmorthVM) {
    guard let defs = makeIOSVocabulary("DEFAULTS", doc: "( -- ) UserDefaults persistent key-value storage", on: vm) else { return }

    vm.define("SET-STR", doc: "( key val -- ) Store a string in UserDefaults", in: defs) { vm in
        let val = try vm.popString()
        let key = try vm.popString()
        UserDefaults.standard.set(val, forKey: key)
    }

    vm.define("GET-STR", doc: "( key -- cstr ) Read a string from UserDefaults", in: defs) { vm in
        let key = try vm.popString()
        try vm.push(string: UserDefaults.standard.string(forKey: key) ?? "")
    }

    vm.define("SET-INT", doc: "( key n -- ) Store an integer in UserDefaults", in: defs) { vm in
        let val = try vm.pop()
        let key = try vm.popString()
        UserDefaults.standard.set(val, forKey: key)
    }

    vm.define("GET-INT", doc: "( key -- n ) Read an integer from UserDefaults", in: defs) { vm in
        let key = try vm.popString()
        try vm.push(Int64(UserDefaults.standard.integer(forKey: key)))
    }

    vm.define("SET-REAL", doc: "( key f -- ) Store a double in UserDefaults", in: defs) { vm in
        let val = try vm.popReal()
        let key = try vm.popString()
        UserDefaults.standard.set(val, forKey: key)
    }

    vm.define("GET-REAL", doc: "( key -- f ) Read a double from UserDefaults", in: defs) { vm in
        let key = try vm.popString()
        try vm.push(real: UserDefaults.standard.double(forKey: key))
    }

    vm.define("SET-BOOL", doc: "( key flag -- ) Store a boolean in UserDefaults", in: defs) { vm in
        let val = try vm.pop() != 0
        let key = try vm.popString()
        UserDefaults.standard.set(val, forKey: key)
    }

    vm.define("GET-BOOL", doc: "( key -- flag ) Read a boolean from UserDefaults (-1 or 0)", in: defs) { vm in
        let key = try vm.popString()
        try vm.push(UserDefaults.standard.bool(forKey: key) ? -1 : 0)
    }

    vm.define("EXISTS?", doc: "( key -- flag ) Return -1 if key exists in UserDefaults", in: defs) { vm in
        let key = try vm.popString()
        try vm.push(UserDefaults.standard.object(forKey: key) != nil ? -1 : 0)
    }

    vm.define("REMOVE", doc: "( key -- ) Remove key from UserDefaults", in: defs) { vm in
        let key = try vm.popString()
        UserDefaults.standard.removeObject(forKey: key)
    }
}

// MARK: - SPEECH

@MainActor
private func registerSpeechVocabulary(on vm: ShmorthVM) {
    guard let speech = makeIOSVocabulary("SPEECH", doc: "( -- ) Text-to-speech via AVSpeechSynthesizer", on: vm) else { return }

    vm.define("SAY", doc: "( cstr -- ) Speak text aloud", in: speech) { vm in
        let text = try vm.popString()
        MainActor.assumeIsolated { ShmorthSpeechManager.shared.speak(text) }
    }

    vm.define("STOP", doc: "( -- ) Stop speaking immediately", in: speech) { _ in
        MainActor.assumeIsolated { ShmorthSpeechManager.shared.stop() }
    }

    vm.define("SPEAKING?", doc: "( -- flag ) Return -1 if currently speaking", in: speech) { vm in
        let speaking = MainActor.assumeIsolated { ShmorthSpeechManager.shared.synthesizer.isSpeaking }
        try vm.push(speaking ? -1 : 0)
    }
}

// MARK: - URL

@MainActor
private func registerURLVocabulary(on vm: ShmorthVM) {
    guard let urlVoc = makeIOSVocabulary("URL", doc: "( -- ) Open URLs and deep links", on: vm) else { return }

    vm.define("OPEN", doc: "( cstr -- flag ) Open URL string; returns -1 if valid", in: urlVoc) { vm in
        let raw = try vm.popString()
        let ok = MainActor.assumeIsolated { () -> Bool in
            guard let url = URL(string: raw) else { return false }
            UIApplication.shared.open(url)
            return true
        }
        try vm.push(ok ? -1 : 0)
    }

    vm.define("CAN-OPEN?", doc: "( cstr -- flag ) Return -1 if URL can be opened", in: urlVoc) { vm in
        let raw = try vm.popString()
        let ok = MainActor.assumeIsolated { () -> Bool in
            guard let url = URL(string: raw) else { return false }
            return UIApplication.shared.canOpenURL(url)
        }
        try vm.push(ok ? -1 : 0)
    }
}

// MARK: - APP

@MainActor
private func registerAppVocabulary(on vm: ShmorthVM) {
    guard let app = makeIOSVocabulary("APP", doc: "( -- ) App metadata and runtime controls", on: vm) else { return }

    vm.define("BUNDLE-ID", doc: "( -- cstr ) App bundle identifier", in: app) { vm in
        try vm.push(string: Bundle.main.bundleIdentifier ?? "")
    }

    vm.define("VERSION", doc: "( -- cstr ) Marketing version string", in: app) { vm in
        let v = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        try vm.push(string: v)
    }

    vm.define("BUILD", doc: "( -- cstr ) Build number string", in: app) { vm in
        let b = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? ""
        try vm.push(string: b)
    }

    vm.define("IDLE-TIMER", doc: "( flag -- ) Enable (-1) or disable (0) screen idle timer", in: app) { vm in
        let disabled = try vm.pop() == 0
        MainActor.assumeIsolated { UIApplication.shared.isIdleTimerDisabled = disabled }
    }
}

// MARK: - AUTH (Biometrics)

@MainActor
private func registerAuthVocabulary(on vm: ShmorthVM) {
    guard let auth = makeIOSVocabulary("AUTH", doc: "( -- ) Biometric availability via LocalAuthentication", on: vm) else { return }

    vm.define("BIOMETRY-TYPE", doc: "( -- n ) 0=none 1=TouchID 2=FaceID 3=OpticID", in: auth) { vm in
        let ctx = LAContext()
        var err: NSError?
        _ = ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &err)
        try vm.push(Int64(ctx.biometryType.rawValue))
    }

    vm.define("CAN-EVAL?", doc: "( -- flag ) Return -1 if biometric auth is available", in: auth) { vm in
        let ctx = LAContext()
        var err: NSError?
        let ok = ctx.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &err)
        try vm.push(ok ? -1 : 0)
    }
}

// MARK: - SHARE

@MainActor
private func registerShareVocabulary(on vm: ShmorthVM) {
    guard let share = makeIOSVocabulary("SHARE", doc: "( -- ) System share sheet (UIActivityViewController)", on: vm) else { return }

    vm.define("TEXT", doc: "( cstr -- ) Present system share sheet for text", in: share) { vm in
        let text = try vm.popString()
        MainActor.assumeIsolated {
            presentActivitySheet(items: [text])
        }
    }

    vm.define("URL", doc: "( cstr -- ) Present system share sheet for a URL", in: share) { vm in
        let raw = try vm.popString()
        MainActor.assumeIsolated {
            guard let url = URL(string: raw) else { return }
            presentActivitySheet(items: [url])
        }
    }
}

@MainActor
private func presentActivitySheet(items: [Any]) {
    guard let scene = UIApplication.shared.connectedScenes
        .compactMap({ $0 as? UIWindowScene })
        .first(where: { $0.activationState == .foregroundActive }),
          let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
        return
    }
    var top = root
    while let presented = top.presentedViewController {
        top = presented
    }
    let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
    if let popover = activity.popoverPresentationController {
        popover.sourceView = top.view
        popover.sourceRect = CGRect(x: top.view.bounds.midX, y: top.view.bounds.midY, width: 1, height: 1)
    }
    top.present(activity, animated: true)
}
