import Foundation
import Shmorth

struct TranscriptEntry: Identifiable, Equatable {
    enum Kind: Equatable {
        case input(compiling: Bool)
        case output
        case error
        case system
    }

    let id = UUID()
    let kind: Kind
    let text: String
}

@MainActor
final class ShmorthSession: ObservableObject {
    @Published private(set) var entries: [TranscriptEntry] = []
    @Published private(set) var stack: [Int64] = []
    @Published private(set) var isCompiling = false
    @Published private(set) var base: Int64 = 10
    @Published private(set) var trace = false
    @Published private(set) var history: [String] = []
    @Published private(set) var lastRunStatus: (text: String, isError: Bool)?
    @Published private(set) var knownWords: Set<String> = []
    @Published private(set) var completionWords: [DocWord] = []
    @Published var editorText: String = ""

    let uiStore = ShmorthUIStore()
    let drawStore = ShmorthDrawStore()
    let objcStore = ShmorthObjCStore()
    let timerManager = ShmorthTimerManager()
    let netManager = ShmorthNetManager()
    let sqliteManager = ShmorthSQLiteManager()
    let locationManager = ShmorthLocationManager()
    let motionManager = ShmorthMotionManager()
    let audioManager = ShmorthAudioManager()
    let reachabilityManager = ShmorthReachabilityManager()
    let docPickerManager = ShmorthDocPickerManager()
    let eventKitManager = ShmorthEventKitManager()
    let photosManager = ShmorthPhotosManager()
    let mapStore = ShmorthMapStore()
    let chartStore = ShmorthChartStore()
    let webStore = ShmorthWebStore()
    let contactsManager = ShmorthContactsManager()
    let cameraStore = ShmorthCameraStore()
    let sttManager = ShmorthSTTManager()
    let bleManager = ShmorthBLEManager()
    private let workspaceURL: URL
    private var vm: ShmorthVM?

    init(workspaceURL: URL = WorkspaceStore.defaultWorkspaceURL) {
        self.workspaceURL = workspaceURL
        createVM()
    }

    private func createVM() {
        uiStore.clear()
        drawStore.clear()
        mapStore.clear()
        chartStore.clear()
        webStore.clear()
        objcStore.clear()
        timerManager.cancelAll()
        sqliteManager.close()
        locationManager.stop()
        motionManager.stop()
        audioManager.stop()
        reachabilityManager.stop()
        sttManager.stop()
        bleManager.stop()
        FileManager.default.changeCurrentDirectoryPath(workspaceURL.path)
        do {
            let newVM = try ShmorthVM(registerBuiltins: true)
            registerWorkspaceInclude(on: newVM)
            registerShmorthNotificationPrimitives(on: newVM)
            registerShmorthObjCPrimitives(on: newVM, store: objcStore) { [weak self] code in
                self?.evaluate(code)
            }
            registerShmorthIOSPrimitives(on: newVM)
            registerShmorthSystemPrimitives(
                on: newVM,
                reachabilityManager: reachabilityManager,
                docPickerManager: docPickerManager
            ) { [weak self] code in
                self?.evaluate(code)
            }
            registerShmorthExtrasPrimitives(
                on: newVM,
                eventKitManager: eventKitManager,
                photosManager: photosManager,
                mapStore: mapStore,
                chartStore: chartStore
            ) { [weak self] code in
                self?.evaluate(code)
            }
            registerShmorthWebPrimitives(on: newVM, store: webStore)
            registerShmorthContactsPrimitives(on: newVM, manager: contactsManager)
            registerShmorthHardwarePrimitives(
                on: newVM,
                cameraStore: cameraStore,
                sttManager: sttManager,
                bleManager: bleManager
            ) { [weak self] code in
                self?.evaluate(code)
            }
            registerShmorthSensorsMediaPrimitives(
                on: newVM,
                locationManager: locationManager,
                motionManager: motionManager,
                audioManager: audioManager
            )
            registerShmorthAppPrimitives(
                on: newVM,
                timerManager: timerManager,
                netManager: netManager,
                sqliteManager: sqliteManager
            ) { [weak self] code in
                self?.evaluate(code)
            }
            registerShmorthUIPrimitives(on: newVM, store: uiStore) { [weak self] code in
                self?.evaluate(code)
            }
            registerShmorthCanvasPrimitives(on: newVM, store: drawStore)
            try newVM.eval("VOCABULARY USER ALSO USER DEFINITIONS")
            vm = newVM
            syncState(from: newVM)
            entries = [
                TranscriptEntry(
                    kind: .system,
                    text: "shmorth v0.1 ready. Try: 2 3 + .  or  WORDS  or open Editor for a UI demo."
                )
            ]
        } catch {
            vm = nil
            entries = [
                TranscriptEntry(
                    kind: .error,
                    text: "Failed to start VM: \(error)"
                )
            ]
        }
    }

    func evaluate(_ rawInput: String, displayInput: String? = nil) {
        let trimmed = rawInput.straightQuotes.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        guard let vm else {
            entries.append(TranscriptEntry(kind: .error, text: "VM is not initialized."))
            return
        }

        let wasCompiling = vm.isCompiling
        let shownText = displayInput ?? trimmed
        entries.append(TranscriptEntry(kind: .input(compiling: wasCompiling), text: shownText))
        if history.last != shownText {
            history.append(shownText)
        }

        do {
            let output = try vm.evalCapturingOutput(trimmed)
            let cleaned = output.trimmingCharacters(in: .newlines)
            if !cleaned.isEmpty {
                entries.append(TranscriptEntry(kind: .output, text: cleaned))
                lastRunStatus = (cleaned, false)
            } else {
                lastRunStatus = ("ok (stack: \(vm.stackDepth))", false)
            }
        } catch let error as ShmorthError {
            let detail: String
            if error == .undefinedWord, !vm.currentToken.isEmpty {
                detail = "Undefined word '\(vm.currentToken)'"
            } else {
                detail = error.description
            }
            let msg = "Error: \(detail)"
            entries.append(TranscriptEntry(kind: .error, text: msg))
            lastRunStatus = (msg, true)
            vm.resetState()
        } catch {
            let msg = "Error: \(error.localizedDescription)"
            entries.append(TranscriptEntry(kind: .error, text: msg))
            lastRunStatus = (msg, true)
            vm.resetState()
        }

        syncState(from: vm)
    }

    func runFile(_ file: WorkspaceFile, resetBeforeRun: Bool = false) {
        if resetBeforeRun {
            createVM()
        }
        try? file.content.write(to: file.url, atomically: true, encoding: .utf8)
        _ = try? vm?.evalCapturingOutput("1 WALKBACK")
        let display = "INCLUDE \(file.name)"
        if file.name.rangeOfCharacter(from: .whitespacesAndNewlines) == nil {
            evaluate("ALSO FILEIO INCLUDE \(file.name)", displayInput: display)
        } else {
            evaluate(file.content, displayInput: display)
        }
    }

    func runEditor() {
        evaluate(editorText)
    }

    func clearTranscript() {
        entries.removeAll()
    }

    func clearStack() {
        guard let vm else { return }
        _ = try? vm.eval("CLEAR")
        syncState(from: vm)
    }

    func resetVM() {
        history.removeAll()
        createVM()
    }

    func setBase(_ newBase: Int64) {
        guard let vm else { return }
        vm.base = newBase
        syncState(from: vm)
    }

    func toggleTrace() {
        guard let vm else { return }
        vm.trace.toggle()
        syncState(from: vm)
    }

    func formatCell(_ value: Int64) -> String {
        if base == 16 {
            let hex = String(UInt64(bitPattern: value), radix: 16, uppercase: true)
            return "0x\(hex)"
        }
        return String(value)
    }

    func loadDocumentation() -> [DocVocab] {
        guard let vm else { return [] }

        var orderedVocabs: [(vocab: ShmorthVocab, orderIndex: Int?)] = []
        var seenVocabPtrs: Set<UnsafeMutableRawPointer> = []

        for (index, vocab) in vm.searchOrder.enumerated() {
            guard seenVocabPtrs.insert(UnsafeMutableRawPointer(vocab.raw)).inserted else { continue }
            orderedVocabs.append((vocab, index))
        }
        for vocab in vm.vocabularies {
            guard seenVocabPtrs.insert(UnsafeMutableRawPointer(vocab.raw)).inserted else { continue }
            orderedVocabs.append((vocab, nil))
        }

        return orderedVocabs.compactMap { entry in
            let vocab = entry.vocab
            guard let name = vocab.name else { return nil }
            var seen: Set<String> = []
            let words = vocab.words()
                .compactMap { word -> DocWord? in
                    guard let wordName = word.name else { return nil }
                    let key = wordName.uppercased()
                    guard !seen.contains(key) else { return nil }
                    seen.insert(key)
                    let parsed = Self.parseDocstring(word.doc)
                    return DocWord(
                        id: "\(name)::\(wordName)",
                        name: wordName,
                        vocab: name,
                        stackEffect: parsed.stackEffect,
                        summary: parsed.summary,
                        isImmediate: word.isImmediate
                    )
                }
                .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
            guard !words.isEmpty else { return nil }
            return DocVocab(id: name, name: name, words: words, searchOrderIndex: entry.orderIndex)
        }
    }

    private static func parseDocstring(_ raw: String?) -> (stackEffect: String?, summary: String) {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return (nil, "No documentation")
        }
        if raw.hasPrefix("("), let closeIndex = raw.firstIndex(of: ")") {
            let effect = String(raw[...closeIndex])
            let remainder = raw[raw.index(after: closeIndex)...]
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return (effect, remainder.isEmpty ? "No description" : remainder)
        }
        return (nil, raw)
    }

    private func registerWorkspaceInclude(on vm: ShmorthVM) {
        guard let fileio = vm.vocab(named: "FILEIO") else { return }
        let baseURL = workspaceURL
        vm.define("INCLUDE", doc: "( \"filename\" -- ) Load and evaluate file", in: fileio) { vm in
            guard let filename = vm.nextToken(), !filename.isEmpty else {
                throw ShmorthError.syntax
            }
            let targetURL: URL
            if filename.hasPrefix("/") {
                targetURL = URL(fileURLWithPath: filename)
            } else {
                let candidate = baseURL.appendingPathComponent(filename)
                if FileManager.default.fileExists(atPath: candidate.path) {
                    targetURL = candidate
                } else {
                    targetURL = URL(fileURLWithPath: filename)
                }
            }
            try vm.load(url: targetURL)
        }
    }

    private func syncState(from vm: ShmorthVM) {
        stack = vm.stack
        isCompiling = vm.isCompiling
        base = vm.base
        trace = vm.trace

        let docs = loadDocumentation()
        var words: Set<String> = []
        var flatDocs: [DocWord] = []
        for vocab in docs {
            for word in vocab.words {
                words.insert(word.name.uppercased())
                flatDocs.append(word)
            }
        }
        knownWords = words
        completionWords = flatDocs
    }
}

private extension String {
    var straightQuotes: String {
        replacingOccurrences(of: "\u{201C}", with: "\"")
            .replacingOccurrences(of: "\u{201D}", with: "\"")
            .replacingOccurrences(of: "\u{2018}", with: "'")
            .replacingOccurrences(of: "\u{2019}", with: "'")
    }
}
