import AVFoundation
import CoreBluetooth
import Foundation
import Shmorth
import Speech
import SwiftUI
import UIKit

private func makeHWVocabulary(_ name: String, doc: String, on vm: ShmorthVM) -> ShmorthVocab? {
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

// MARK: - CAMERA (QR/Barcode Scanner)

@MainActor
final class ShmorthCameraStore: ObservableObject {
    @Published var isPresented: Bool = false
    @Published var lastCode: String = ""
    var onScanXT: Int64 = 0
    private var runAction: (@MainActor (Int64) -> Void)?

    func clear() {
        isPresented = false
        lastCode = ""
        onScanXT = 0
    }

    func bind(runAction: @escaping @MainActor (Int64) -> Void) {
        self.runAction = runAction
    }

    func handleScannedCode(_ code: String) {
        lastCode = code
        isPresented = false
        if onScanXT != 0 {
            runAction?(onScanXT)
        }
    }
}

private final class QRScannerViewController: UIViewController, AVCaptureMetadataOutputObjectsDelegate {
    var onCode: ((String) -> Void)?
    private var session: AVCaptureSession?
    private var previewLayer: AVCaptureVideoPreviewLayer?

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        let capture = AVCaptureSession()
        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device),
              capture.canAddInput(input) else {
            return
        }
        capture.addInput(input)
        let output = AVCaptureMetadataOutput()
        if capture.canAddOutput(output) {
            capture.addOutput(output)
            output.setMetadataObjectsDelegate(self, queue: .main)
            output.metadataObjectTypes = [.qr, .ean13, .ean8, .code128]
        }
        let preview = AVCaptureVideoPreviewLayer(session: capture)
        preview.frame = view.layer.bounds
        preview.videoGravity = .resizeAspectFill
        view.layer.addSublayer(preview)
        previewLayer = preview
        session = capture
        DispatchQueue.global(qos: .userInitiated).async {
            capture.startRunning()
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        previewLayer?.frame = view.bounds
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        session?.stopRunning()
    }

    nonisolated func metadataOutput(
        _ output: AVCaptureMetadataOutput,
        didOutput metadataObjects: [AVMetadataObject],
        from connection: AVCaptureConnection
    ) {
        guard let obj = metadataObjects.first as? AVMetadataMachineReadableCodeObject,
              let value = obj.stringValue else { return }
        Task { @MainActor in
            self.session?.stopRunning()
            self.onCode?(value)
        }
    }
}

private struct QRScannerRepresentable: UIViewControllerRepresentable {
    var onCode: (String) -> Void

    func makeUIViewController(context: Context) -> QRScannerViewController {
        let vc = QRScannerViewController()
        vc.onCode = onCode
        return vc
    }

    func updateUIViewController(_ uiViewController: QRScannerViewController, context: Context) {}
}

struct ShmorthCameraScannerSheet: View {
    @ObservedObject var store: ShmorthCameraStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            QRScannerRepresentable { code in
                store.handleScannedCode(code)
            }
            .navigationTitle("Scan QR / Barcode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}

// MARK: - STT (Speech-to-Text)

@MainActor
final class ShmorthSTTManager {
    private let recognizer = SFSpeechRecognizer()
    private let audioEngine = AVAudioEngine()
    private var request: SFSpeechAudioBufferRecognitionRequest?
    private var task: SFSpeechRecognitionTask?
    var transcript: String = ""
    var isListening: Bool = false

    func requestAuth() {
        SFSpeechRecognizer.requestAuthorization { _ in }
    }

    func start() -> Bool {
        stop()
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            return false
        }
        let req = SFSpeechAudioBufferRecognitionRequest()
        req.shouldReportPartialResults = true
        request = req
        let inputNode = audioEngine.inputNode
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
            req.append(buffer)
        }
        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            return false
        }
        isListening = true
        task = recognizer?.recognitionTask(with: req) { [weak self] result, error in
            let text = result?.bestTranscription.formattedString
            let done = (result?.isFinal ?? false) || error != nil
            Task { @MainActor in
                if let text { self?.transcript = text }
                if done { self?.stop() }
            }
        }
        return true
    }

    func stop() {
        if audioEngine.isRunning {
            audioEngine.stop()
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        request?.endAudio()
        request = nil
        task?.cancel()
        task = nil
        isListening = false
    }
}

// MARK: - BLE (CoreBluetooth Scanner)

@MainActor
final class ShmorthBLEManager: NSObject, CBCentralManagerDelegate {
    private var central: CBCentralManager?
    var isPoweredOn: Bool = false
    var discoveredNames: [String] = []

    func start() {
        discoveredNames.removeAll()
        if central == nil {
            central = CBCentralManager(delegate: self, queue: .main)
        } else if central?.state == .poweredOn {
            central?.scanForPeripherals(withServices: nil)
        }
    }

    func stop() {
        central?.stopScan()
    }

    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        let powered = central.state == .poweredOn
        Task { @MainActor in
            self.isPoweredOn = powered
            if powered {
                self.central?.scanForPeripherals(withServices: nil)
            }
        }
    }

    nonisolated func centralManager(
        _ central: CBCentralManager,
        didDiscover peripheral: CBPeripheral,
        advertisementData: [String: Any],
        rssi RSSI: NSNumber
    ) {
        let name = peripheral.name ?? peripheral.identifier.uuidString
        Task { @MainActor in
            if !self.discoveredNames.contains(name) {
                self.discoveredNames.append(name)
            }
        }
    }
}

// MARK: - Registration

@MainActor
func registerShmorthHardwarePrimitives(
    on vm: ShmorthVM,
    cameraStore: ShmorthCameraStore,
    sttManager: ShmorthSTTManager,
    bleManager: ShmorthBLEManager,
    runAction: @escaping @MainActor (Int64) -> Void
) {
    cameraStore.bind(runAction: runAction)

    // MARK: CAMERA
    if let cam = makeHWVocabulary("CAMERA", doc: "( -- ) Camera QR/barcode scanner", on: vm) {
        vm.define("SCAN", doc: "( xt -- ) Open QR/barcode scanner sheet and invoke xt on scan", in: cam) { vm in
            let xt = try vm.pop()
            MainActor.assumeIsolated {
                cameraStore.onScanXT = xt
                cameraStore.isPresented = true
            }
        }
        vm.define("LAST-CODE", doc: "( -- cstr ) Last scanned QR/barcode string", in: cam) { vm in
            let c = MainActor.assumeIsolated { cameraStore.lastCode }
            try vm.push(string: c)
        }
        vm.define("HIDE", doc: "( -- ) Dismiss scanner sheet", in: cam) { _ in
            MainActor.assumeIsolated { cameraStore.isPresented = false }
        }
    }

    // MARK: STT
    if let stt = makeHWVocabulary("STT", doc: "( -- ) Speech-to-text recognition via Speech framework", on: vm) {
        vm.define("AUTH", doc: "( -- ) Request speech recognition authorization", in: stt) { _ in
            MainActor.assumeIsolated { sttManager.requestAuth() }
        }
        vm.define("START", doc: "( -- flag ) Start live speech recognition", in: stt) { vm in
            let ok = MainActor.assumeIsolated { sttManager.start() }
            try vm.push(ok ? -1 : 0)
        }
        vm.define("STOP", doc: "( -- ) Stop live speech recognition", in: stt) { _ in
            MainActor.assumeIsolated { sttManager.stop() }
        }
        vm.define("TEXT", doc: "( -- cstr ) Current transcribed text", in: stt) { vm in
            let t = MainActor.assumeIsolated { sttManager.transcript }
            try vm.push(string: t)
        }
        vm.define("LISTENING?", doc: "( -- flag ) Return -1 if actively listening", in: stt) { vm in
            let l = MainActor.assumeIsolated { sttManager.isListening }
            try vm.push(l ? -1 : 0)
        }
    }

    // MARK: BLE
    if let ble = makeHWVocabulary("BLE", doc: "( -- ) Bluetooth LE peripheral scanning via CoreBluetooth", on: vm) {
        vm.define("START", doc: "( -- ) Start scanning for BLE peripherals", in: ble) { _ in
            MainActor.assumeIsolated { bleManager.start() }
        }
        vm.define("STOP", doc: "( -- ) Stop scanning for BLE peripherals", in: ble) { _ in
            MainActor.assumeIsolated { bleManager.stop() }
        }
        vm.define("POWERED-ON?", doc: "( -- flag ) Return -1 if Bluetooth is powered on", in: ble) { vm in
            let on = MainActor.assumeIsolated { bleManager.isPoweredOn }
            try vm.push(on ? -1 : 0)
        }
        vm.define("COUNT", doc: "( -- n ) Number of discovered BLE peripherals", in: ble) { vm in
            let n = MainActor.assumeIsolated { Int64(bleManager.discoveredNames.count) }
            try vm.push(n)
        }
        vm.define("DEVICES", doc: "( -- cstr ) Newline-separated discovered BLE device names", in: ble) { vm in
            let list = MainActor.assumeIsolated { bleManager.discoveredNames.joined(separator: "\n") }
            try vm.push(string: list)
        }
    }
}
