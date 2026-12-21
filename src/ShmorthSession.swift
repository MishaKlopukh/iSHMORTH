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

struct ShmorthErrorInfo: Equatable {
    let message: String
    let file: String?
    let line: Int?
    let token: String
    let traceback: [String]
    let stackSnapshot: [Int64]
    let hint: String?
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
    @Published private(set) var lastError: ShmorthErrorInfo?
    @Published private(set) var knownWords: Set<String> = []
    @Published private(set) var completionWords: [DocWord] = []
    @Published private(set) var searchOrderNames: [String] = []
    @Published private(set) var currentVocabName: String = "USER"
    @Published var editorText: String = ""
    private var currentSourceFile: String?
    private var lastErrorFile: String?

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
        netManager.clear()
        sqliteManager.close()
        locationManager.stop()
        motionManager.stop()
        audioManager.stop()
        reachabilityManager.stop()
        docPickerManager.clear()
        photosManager.clear()
        cameraStore.clear()
        ShmorthLifecycleManager.shared.clear()
        sttManager.stop()
        bleManager.stop()
        FileManager.default.changeCurrentDirectoryPath(workspaceURL.path)
        do {
            let newVM = try ShmorthVM(registerBuiltins: true)
            registerWorkspaceInclude(on: newVM)
            registerShmorthNotificationPrimitives(on: newVM)
            registerShmorthObjCPrimitives(on: newVM, store: objcStore) { [weak self] xt in
                self?.executeXT(xt)
            }
            registerShmorthIOSPrimitives(on: newVM)
            registerShmorthSystemPrimitives(
                on: newVM,
                reachabilityManager: reachabilityManager,
                docPickerManager: docPickerManager
            ) { [weak self] xt in
                self?.executeXT(xt)
            }
            registerShmorthExtrasPrimitives(
                on: newVM,
                eventKitManager: eventKitManager,
                photosManager: photosManager,
                mapStore: mapStore,
                chartStore: chartStore
            ) { [weak self] xt in
                self?.executeXT(xt)
            }
            registerShmorthWebPrimitives(on: newVM, store: webStore)
            registerShmorthContactsPrimitives(on: newVM, manager: contactsManager)
            registerShmorthHardwarePrimitives(
                on: newVM,
                cameraStore: cameraStore,
                sttManager: sttManager,
                bleManager: bleManager
            ) { [weak self] xt in
                self?.executeXT(xt)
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
            ) { [weak self] xt in
                self?.executeXT(xt)
            }
            registerShmorthUIPrimitives(on: newVM, store: uiStore) { [weak self] xt in
                self?.executeXT(xt)
            }
            registerShmorthCanvasPrimitives(on: newVM, store: drawStore)
            try newVM.eval("VOCABULARY USER ALSO USER DEFINITIONS")
            newVM.rawContext.pointee.walkback = 1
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

    func evaluate(_ rawInput: String, displayInput: String? = nil, sourceFile: String? = nil) {
        let trimmed = rawInput.straightQuotes.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        guard let vm else {
            entries.append(TranscriptEntry(kind: .error, text: "VM is not initialized."))
            return
        }

        let prevSourceFile = currentSourceFile
        if let sourceFile {
            currentSourceFile = sourceFile
        }
        defer { currentSourceFile = prevSourceFile }

        let wasCompiling = vm.isCompiling
        let shownText = displayInput ?? trimmed
        entries.append(TranscriptEntry(kind: .input(compiling: wasCompiling), text: shownText))
        if history.last != shownText {
            history.append(shownText)
        }

        do {
            lastError = nil
            lastErrorFile = nil
            vm.rawContext.pointee.walkback = 1
            vm.rawContext.pointee.wb_len = 0
            let output = try vm.evalCapturingOutput(trimmed)
            let cleaned = output.trimmingCharacters(in: .newlines)
            if !cleaned.isEmpty {
                entries.append(TranscriptEntry(kind: .output, text: cleaned))
                lastRunStatus = (cleaned, false)
            } else {
                lastRunStatus = ("ok (stack: \(vm.stackDepth))", false)
            }
        } catch let error as ShmorthError {
            let errInfo = buildErrorInfo(error: error, vm: vm)
            lastError = errInfo
            let msg = formatErrorTranscript(errInfo)
            entries.append(TranscriptEntry(kind: .error, text: msg))
            let shortLine = errInfo.line.map { "Line \($0): " } ?? ""
            lastRunStatus = ("\(shortLine)\(errInfo.message)", true)
            vm.resetState()
            vm.rawContext.pointee.walkback = 1
        } catch {
            let msg = "Error: \(error.localizedDescription)"
            entries.append(TranscriptEntry(kind: .error, text: msg))
            lastRunStatus = (msg, true)
            vm.resetState()
            vm.rawContext.pointee.walkback = 1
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
            evaluate("ALSO FILEIO INCLUDE \(file.relativePath)", displayInput: display, sourceFile: file.relativePath)
        } else {
            evaluate(file.content, displayInput: display, sourceFile: file.relativePath)
        }
    }

    func runEditor() {
        evaluate(editorText)
    }

    func executeXT(_ xt: Int64) {
        guard xt != 0 else { return }
        guard let vm else {
            entries.append(TranscriptEntry(kind: .error, text: "VM is not initialized."))
            return
        }

        let validWordName = vm.wordName(forXT: xt)
        do {
            lastError = nil
            lastErrorFile = nil
            vm.rawContext.pointee.walkback = 1
            vm.rawContext.pointee.wb_len = 0
            let output = try vm.executeCapturingOutput(xt: xt)
            let cleaned = output.trimmingCharacters(in: .newlines)
            if !cleaned.isEmpty {
                entries.append(TranscriptEntry(kind: .output, text: cleaned))
                lastRunStatus = (cleaned, false)
            } else {
                lastRunStatus = ("ok (stack: \(vm.stackDepth))", false)
            }
        } catch let error as ShmorthError {
            var errInfo = buildErrorInfo(error: error, vm: vm)
            if validWordName == nil {
                errInfo = ShmorthErrorInfo(
                    message: "Invalid execution token (\(xt))",
                    file: errInfo.file,
                    line: errInfo.line,
                    token: errInfo.token,
                    traceback: errInfo.traceback,
                    stackSnapshot: errInfo.stackSnapshot,
                    hint: "Pass an xt from ' WORD, ['] WORD, :NONAME ... ;, or 0."
                )
            }
            lastError = errInfo
            let msg = formatErrorTranscript(errInfo)
            entries.append(TranscriptEntry(kind: .error, text: msg))
            let shortLine = errInfo.line.map { "Line \($0): " } ?? ""
            lastRunStatus = ("\(shortLine)\(errInfo.message)", true)
            vm.resetState()
            vm.rawContext.pointee.walkback = 1
        } catch {
            let msg = "Error: \(error.localizedDescription)"
            entries.append(TranscriptEntry(kind: .error, text: msg))
            lastRunStatus = (msg, true)
            vm.resetState()
            vm.rawContext.pointee.walkback = 1
        }

        syncState(from: vm)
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

    private func buildErrorInfo(error: ShmorthError, vm: ShmorthVM) -> ShmorthErrorInfo {
        let ctx = vm.rawContext.pointee
        let line: Int? = ctx.err_line > 0 ? Int(ctx.err_line) : nil
        let token = vm.currentToken
        var hint: String? = nil
        let message: String

        if error == .undefinedWord, !token.isEmpty {
            let matches = findVocabularies(containing: token, in: vm)
            message = "Undefined word '\(token)'"
            if !matches.isEmpty {
                let list = matches.joined(separator: ", ")
                let suggestion = matches.count == 1 ? "ALSO \(matches[0])" : "ALSO <vocab>"
                hint = "Found in [\(list)]. Try: \(suggestion)"
            }
        } else {
            message = error.description
        }

        // Capture return-stack walkback frames from innermost (most recent) to outermost
        var frames = vm.walkbackNames()
        if frames.isEmpty, ctx.state != 0,
           let current = ctx.current,
           let head = current.pointee.head,
           let namePtr = head.pointee.name {
            frames.append("compiling \(String(cString: namePtr))")
        }

        return ShmorthErrorInfo(
            message: message,
            file: lastErrorFile ?? currentSourceFile,
            line: line,
            token: token,
            traceback: frames,
            stackSnapshot: vm.stack,
            hint: hint
        )
    }

    private func formatErrorTranscript(_ info: ShmorthErrorInfo) -> String {
        var lines: [String] = []
        let loc: String
        switch (info.file, info.line) {
        case (let f?, let l?): loc = " (\(f):\(l))"
        case (let f?, nil):    loc = " (\(f))"
        case (nil, let l?):    loc = " (line \(l))"
        case (nil, nil):       loc = ""
        }
        lines.append("Error\(loc): \(info.message)")
        if let hint = info.hint {
            lines.append("  Hint: \(hint)")
        }
        if !info.traceback.isEmpty {
            lines.append("  Traceback (most recent call first):")
            for (idx, frame) in info.traceback.enumerated() {
                lines.append("    #\(idx) \(frame)")
            }
        }
        let stackStr = info.stackSnapshot.isEmpty
            ? "<empty>"
            : info.stackSnapshot.map(formatCell).joined(separator: " ")
        lines.append("  Stack: [\(stackStr)]")
        return lines.joined(separator: "\n")
    }

    private func findVocabularies(containing token: String, in vm: ShmorthVM) -> [String] {
        let upper = token.uppercased()
        var found: [String] = []
        for vocab in vm.vocabularies {
            guard let vocabName = vocab.name else { continue }
            if vocab.words().contains(where: { ($0.name?.uppercased() ?? "") == upper }) {
                if !found.contains(vocabName) {
                    found.append(vocabName)
                }
            }
        }
        return found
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
        vm.define("INCLUDE", doc: "( \"filename\" -- ) Load and evaluate file", in: fileio) { [weak self] vm in
            guard let filename = vm.nextToken(), !filename.isEmpty else {
                throw ShmorthError.syntax
            }
            let targetURL: URL
            let displayName: String
            if filename.hasPrefix("/") {
                targetURL = URL(fileURLWithPath: filename)
                displayName = targetURL.lastPathComponent
            } else {
                let candidate = baseURL.appendingPathComponent(filename)
                if FileManager.default.fileExists(atPath: candidate.path) {
                    targetURL = candidate
                } else {
                    targetURL = URL(fileURLWithPath: filename)
                }
                displayName = filename
            }
            let prevFile = MainActor.assumeIsolated { () -> String? in
                let prev = self?.currentSourceFile
                self?.currentSourceFile = displayName
                return prev
            }
            do {
                try vm.load(url: targetURL)
                MainActor.assumeIsolated { self?.currentSourceFile = prevFile }
            } catch {
                MainActor.assumeIsolated {
                    if self?.lastErrorFile == nil {
                        self?.lastErrorFile = displayName
                    }
                    self?.currentSourceFile = prevFile
                }
                throw error
            }
        }
    }

    private func syncState(from vm: ShmorthVM) {
        stack = vm.stack
        isCompiling = vm.isCompiling
        base = vm.base
        trace = vm.trace
        searchOrderNames = vm.searchOrder.compactMap(\.name)
        if let cur = vm.rawContext.pointee.current, let namePtr = cur.pointee.name {
            currentVocabName = String(cString: namePtr)
        } else {
            currentVocabName = "(none)"
        }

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
