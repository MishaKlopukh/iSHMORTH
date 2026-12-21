import Foundation
import Network
import Shmorth
import UIKit
import UniformTypeIdentifiers

private func makeSysVocabulary(_ name: String, doc: String, on vm: ShmorthVM) -> ShmorthVocab? {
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

// MARK: - REACHABILITY Manager (NWPathMonitor)

@MainActor
final class ShmorthReachabilityManager {
    private var monitor: NWPathMonitor?
    private let queue = DispatchQueue(label: "com.justmisha.iSHMORTH.reachability")
    var isConnected: Bool = false
    var isExpensive: Bool = false
    var isWiFi: Bool = false
    var isCellular: Bool = false

    func start() {
        stop()
        let m = NWPathMonitor()
        m.pathUpdateHandler = { [weak self] path in
            let connected = path.status == .satisfied
            let expensive = path.isExpensive
            let wifi = path.usesInterfaceType(.wifi)
            let cellular = path.usesInterfaceType(.cellular)
            Task { @MainActor in
                self?.isConnected = connected
                self?.isExpensive = expensive
                self?.isWiFi = wifi
                self?.isCellular = cellular
            }
        }
        monitor = m
        m.start(queue: queue)
    }

    func stop() {
        monitor?.cancel()
        monitor = nil
    }
}

// MARK: - DOCPICKER Manager (UIDocumentPickerViewController)

@MainActor
final class ShmorthDocPickerManager: NSObject, UIDocumentPickerDelegate {
    var lastPath: String = ""
    private var callbackXT: Int64 = 0
    private var runAction: (@MainActor (Int64) -> Void)?

    func clear() {
        lastPath = ""
        callbackXT = 0
    }

    func presentOpenPicker(callbackXT: Int64, runAction: @escaping @MainActor (Int64) -> Void) {
        self.callbackXT = callbackXT
        self.runAction = runAction
        guard let top = topViewController() else { return }
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.item], asCopy: true)
        picker.delegate = self
        top.present(picker, animated: true)
    }

    nonisolated func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let first = urls.first else { return }
        let path = first.path
        Task { @MainActor in
            self.lastPath = path
            if self.callbackXT != 0 {
                self.runAction?(self.callbackXT)
            }
        }
    }

    private func topViewController() -> UIViewController? {
        guard let scene = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .first(where: { $0.activationState == .foregroundActive }),
              let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController else {
            return nil
        }
        var top = root
        while let presented = top.presentedViewController {
            top = presented
        }
        return top
    }
}

// MARK: - Registration

@MainActor
func registerShmorthSystemPrimitives(
    on vm: ShmorthVM,
    reachabilityManager: ShmorthReachabilityManager,
    docPickerManager: ShmorthDocPickerManager,
    runAction: @escaping @MainActor (Int64) -> Void
) {
    // MARK: REACHABILITY
    if let reach = makeSysVocabulary("REACHABILITY", doc: "( -- ) Network reachability via NWPathMonitor", on: vm) {
        vm.define("START", doc: "( -- ) Start monitoring network reachability", in: reach) { _ in
            MainActor.assumeIsolated { reachabilityManager.start() }
        }
        vm.define("STOP", doc: "( -- ) Stop monitoring network reachability", in: reach) { _ in
            MainActor.assumeIsolated { reachabilityManager.stop() }
        }
        vm.define("CONNECTED?", doc: "( -- flag ) Return -1 if network is reachable", in: reach) { vm in
            let ok = MainActor.assumeIsolated { reachabilityManager.isConnected }
            try vm.push(ok ? -1 : 0)
        }
        vm.define("EXPENSIVE?", doc: "( -- flag ) Return -1 if connection is expensive (cellular/hotspot)", in: reach) { vm in
            let ok = MainActor.assumeIsolated { reachabilityManager.isExpensive }
            try vm.push(ok ? -1 : 0)
        }
        vm.define("WIFI?", doc: "( -- flag ) Return -1 if connected via Wi-Fi", in: reach) { vm in
            let ok = MainActor.assumeIsolated { reachabilityManager.isWiFi }
            try vm.push(ok ? -1 : 0)
        }
        vm.define("CELLULAR?", doc: "( -- flag ) Return -1 if connected via Cellular", in: reach) { vm in
            let ok = MainActor.assumeIsolated { reachabilityManager.isCellular }
            try vm.push(ok ? -1 : 0)
        }
    }

    // MARK: DOCPICKER
    if let doc = makeSysVocabulary("DOCPICKER", doc: "( -- ) System document picker (UIDocumentPickerViewController)", on: vm) {
        vm.define("OPEN", doc: "( xt -- ) Present file picker; invokes xt when picked", in: doc) { vm in
            let xt = try vm.pop()
            MainActor.assumeIsolated {
                docPickerManager.presentOpenPicker(callbackXT: xt, runAction: runAction)
            }
        }
        vm.define("LAST-PATH", doc: "( -- cstr ) Path of last picked document", in: doc) { vm in
            let path = MainActor.assumeIsolated { docPickerManager.lastPath }
            try vm.push(string: path)
        }
    }
}
