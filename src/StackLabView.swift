import Foundation
import Shmorth
import SwiftUI

// MARK: - Parse-Aware Atomic Step Tokenizer

enum ShmorthStepTokenizer {
    private static let stringOpeners: Set<String> = [
        "S\"", ".\"", "ABORT\"", "DOC\""
    ]

    private static let nameConsumers: Set<String> = [
        ":", "CREATE", "VARIABLE", "2VARIABLE", "CONSTANT", "2CONSTANT",
        "VOCABULARY", "'", "[']", "COMPILE", "[COMPILE]", "FORGET",
        "HELP", "INCLUDE", "SEE"
    ]

    /// Splits Shmorth source into atomic executable step units, stripping comments
    /// and keeping parse-ahead words (e.g. `S" hi"`, `: SQUARE`, `VARIABLE x`) intact.
    static func tokenize(_ source: String) -> [String] {
        let chars = Array(source.replacingOccurrences(of: "\u{201C}", with: "\"")
            .replacingOccurrences(of: "\u{201D}", with: "\"")
            .replacingOccurrences(of: "\u{2018}", with: "'")
            .replacingOccurrences(of: "\u{2019}", with: "'"))
        let n = chars.count
        var i = 0
        var steps: [String] = []

        func skipWS() {
            while i < n && chars[i].isWhitespace { i += 1 }
        }

        func readToken() -> String? {
            skipWS()
            guard i < n else { return nil }
            let start = i
            while i < n && !chars[i].isWhitespace { i += 1 }
            return String(chars[start..<i])
        }

        while let tok = readToken() {
            let upper = tok.uppercased()

            if tok == "\\" {
                while i < n && chars[i] != "\n" { i += 1 }
                continue
            }

            if tok == "(" {
                if i < n && chars[i] == " " { i += 1 }
                while i < n && chars[i] != ")" { i += 1 }
                if i < n && chars[i] == ")" { i += 1 }
                continue
            }

            if stringOpeners.contains(upper) {
                if i < n && chars[i] == " " { i += 1 }
                let bodyStart = i
                while i < n && chars[i] != "\"" {
                    if chars[i] == "\\" && i + 1 < n {
                        i += 2
                    } else {
                        i += 1
                    }
                }
                let body = String(chars[bodyStart..<i])
                if i < n && chars[i] == "\"" { i += 1 }
                steps.append("\(tok) \(body)\"")
                continue
            }

            if nameConsumers.contains(upper) {
                if let next = readToken() {
                    steps.append("\(tok) \(next)")
                } else {
                    steps.append(tok)
                }
                continue
            }

            steps.append(tok)
        }

        return steps
    }
}

// MARK: - Stack Lab View Model

struct StackLabPreset: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let code: String
}

struct NextTokenPreview {
    let token: String
    let vocab: String
    let stackEffect: String?
    let summary: String
    let isImmediate: Bool
}

@MainActor
final class StackLabModel: ObservableObject {
    static let presets: [StackLabPreset] = [
        StackLabPreset(
            id: "rpn",
            title: "1. RPN Arithmetic",
            subtitle: "Watch (10 + 20) * (8 - 3) evaluate without parentheses",
            code: "10 20 + 8 3 - * .S"
        ),
        StackLabPreset(
            id: "gymnastics",
            title: "2. Stack Gymnastics",
            subtitle: "DUP, SWAP, OVER, ROT, -ROT, TUCK, and NIP in motion",
            code: "1 2 DUP DROP SWAP OVER ROT -ROT TUCK NIP"
        ),
        StackLabPreset(
            id: "factoring",
            title: "3. Defining & Factoring Words",
            subtitle: "Watch STATE switch between INTERPRET and COMPILE",
            code: ": SQUARE DUP * ; : HYPOT-SQ SQUARE SWAP SQUARE + ; 3 4 HYPOT-SQ"
        ),
        StackLabPreset(
            id: "loops",
            title: "4. Counted Loop (Factorial)",
            subtitle: "Compute 5! = 120 using DO ... I ... LOOP",
            code: ": FACT 1 SWAP 1+ 1 DO I * LOOP ; 5 FACT"
        ),
        StackLabPreset(
            id: "rstack",
            title: "5. Return Stack Scratch (>R / R>)",
            subtitle: "Evaluate a*x + b cleanly by parking b on the Return Stack",
            code: ": LINEAR SWAP >R * R> + ; 3 10 5 LINEAR"
        ),
        StackLabPreset(
            id: "create-does",
            title: "6. CREATE & DOES> Factory",
            subtitle: "Build custom multiplier words with shared runtime behavior",
            code: ": SCALE-BY CREATE , DOES> @ * ; 1000 SCALE-BY KM->M 7 KM->M"
        ),
        StackLabPreset(
            id: "floats",
            title: "7. 64-Bit Floats on the Stack",
            subtitle: "Toggle 'Float' view below to see IEEE-754 doubles in cells!",
            code: "ALSO FLOAT 9 S>F 16 S>F F+ FSQRT DUP F."
        ),
        StackLabPreset(
            id: "strings",
            title: "8. Strings & Number Formatting",
            subtitle: "Format an integer into a buffer with STRFORM and TYPE",
            code: "ALSO STRING CREATE buf 64 ALLOT 42 S\" Score: %lld\" buf STRFORM TYPE"
        )
    ]

    @Published var sourceCode: String = StackLabModel.presets[0].code
    @Published private(set) var tokens: [String] = []
    @Published private(set) var stepIndex: Int = 0
    @Published private(set) var stack: [Int64] = []
    @Published private(set) var previousDepth: Int = 0
    @Published private(set) var returnStackDepth: Int = 0
    @Published private(set) var isCompiling: Bool = false
    @Published private(set) var base: Int64 = 10
    @Published private(set) var searchOrder: [String] = []
    @Published private(set) var outputLog: String = ""
    @Published private(set) var errorMessage: String? = nil
    @Published private(set) var nextPreview: NextTokenPreview? = nil
    @Published var isPlaying: Bool = false

    private var vm: ShmorthVM?
    private var playTimer: Timer?

    init() {
        loadCode(StackLabModel.presets[0].code)
    }

    func loadCode(_ code: String) {
        stopAutoPlay()
        sourceCode = code
        tokens = ShmorthStepTokenizer.tokenize(code)
        reset()
    }

    func reparseCurrentSource() {
        stopAutoPlay()
        tokens = ShmorthStepTokenizer.tokenize(sourceCode)
        reset()
    }

    func reset() {
        stopAutoPlay()
        stepIndex = 0
        outputLog = ""
        errorMessage = nil
        previousDepth = 0
        createSandboxVM()
        if let vm {
            syncState(from: vm)
        }
    }

    func stepForward() {
        guard stepIndex < tokens.count, errorMessage == nil else {
            stopAutoPlay()
            return
        }
        guard let vm else { return }
        previousDepth = vm.stackDepth
        let tok = tokens[stepIndex]
        do {
            let out = try vm.evalCapturingOutput(tok)
            if !out.isEmpty {
                outputLog += out
            }
            stepIndex += 1
            syncState(from: vm)
            if stepIndex >= tokens.count {
                stopAutoPlay()
            }
        } catch let err as ShmorthError {
            let bad = vm.currentToken.isEmpty ? tok : vm.currentToken
            errorMessage = (err == .undefinedWord)
                ? "Undefined word '\(bad)' (check ALSO <VOCAB> if it lives in a module)"
                : "\(err.description) while executing '\(tok)'"
            stopAutoPlay()
            syncState(from: vm)
        } catch {
            errorMessage = error.localizedDescription
            stopAutoPlay()
        }
    }

    func stepBackward() {
        stopAutoPlay()
        guard stepIndex > 0 else { return }
        let target = stepIndex - 1
        outputLog = ""
        errorMessage = nil
        stepIndex = 0
        previousDepth = 0
        createSandboxVM()
        guard let vm else { return }
        while stepIndex < target && errorMessage == nil {
            previousDepth = vm.stackDepth
            let tok = tokens[stepIndex]
            do {
                let out = try vm.evalCapturingOutput(tok)
                if !out.isEmpty { outputLog += out }
                stepIndex += 1
            } catch {
                break
            }
        }
        syncState(from: vm)
    }

    func runAll() {
        stopAutoPlay()
        while stepIndex < tokens.count && errorMessage == nil {
            stepForward()
        }
    }

    func toggleAutoPlay() {
        if isPlaying {
            stopAutoPlay()
        } else {
            if stepIndex >= tokens.count || errorMessage != nil {
                reset()
            }
            guard !tokens.isEmpty else { return }
            isPlaying = true
            playTimer = Timer.scheduledTimer(withTimeInterval: 0.65, repeats: true) { [weak self] _ in
                Task { @MainActor in
                    self?.stepForward()
                }
            }
        }
    }

    func stopAutoPlay() {
        isPlaying = false
        playTimer?.invalidate()
        playTimer = nil
    }

    private func createSandboxVM() {
        do {
            let fresh = try ShmorthVM(registerBuiltins: true)
            try fresh.eval("VOCABULARY USER ALSO USER DEFINITIONS")
            vm = fresh
        } catch {
            vm = nil
            errorMessage = "Could not start sandbox VM: \(error)"
        }
    }

    private func syncState(from vm: ShmorthVM) {
        stack = vm.stack
        returnStackDepth = vm.returnStackDepth
        isCompiling = vm.isCompiling
        base = vm.base
        searchOrder = vm.searchOrder.compactMap(\.name)
        nextPreview = buildPreview(for: stepIndex < tokens.count ? tokens[stepIndex] : nil, in: vm)
    }

    private func buildPreview(for rawStep: String?, in vm: ShmorthVM) -> NextTokenPreview? {
        guard let rawStep else { return nil }
        let head = rawStep.split(whereSeparator: \.isWhitespace).first.map(String.init) ?? rawStep

        if let word = vm.find(head) {
            let vocabName = findVocabName(for: word, in: vm) ?? "ACTIVE"
            let parsed = parseDoc(word.doc)
            return NextTokenPreview(
                token: rawStep,
                vocab: vocabName,
                stackEffect: parsed.effect,
                summary: parsed.summary,
                isImmediate: word.isImmediate
            )
        }

        if Int64(head, radix: Int(vm.base)) != nil {
            return NextTokenPreview(
                token: rawStep,
                vocab: "LITERAL",
                stackEffect: isCompiling ? "( -- ) [compiles (LIT)]" : "( -- n )",
                summary: isCompiling
                    ? "Compiles 64-bit integer literal \(head) into the current colon definition."
                    : "Pushes 64-bit integer \(head) onto the top of the Data Stack.",
                isImmediate: false
            )
        }

        // Check if word exists in an inactive vocabulary so learner immediately sees why!
        let upper = head.uppercased()
        for vocab in vm.vocabularies {
            if let vName = vocab.name,
               let match = vocab.words().first(where: { ($0.name?.uppercased() ?? "") == upper }) {
                let parsed = parseDoc(match.doc)
                return NextTokenPreview(
                    token: rawStep,
                    vocab: "\(vName) (not in search order — run ALSO \(vName) first!)",
                    stackEffect: parsed.effect,
                    summary: parsed.summary,
                    isImmediate: match.isImmediate
                )
            }
        }

        return NextTokenPreview(
            token: rawStep,
            vocab: "UNKNOWN",
            stackEffect: nil,
            summary: Double(head) != nil
                ? "Bare float literals aren't parsed by core; use `\(Int(Double(head) ?? 0)) S>F` or `S\" \(head)\" STRREAL DROP` with ALSO FLOAT!"
                : "Not found in active dictionary (or requires iOS app Console for UI/hardware bridges).",
            isImmediate: false
        )
    }

    private func findVocabName(for target: ShmorthWord, in vm: ShmorthVM) -> String? {
        for vocab in vm.searchOrder {
            if vocab.words().contains(where: { $0.raw == target.raw }) {
                return vocab.name
            }
        }
        return nil
    }

    private func parseDoc(_ raw: String?) -> (effect: String?, summary: String) {
        guard let raw = raw?.trimmingCharacters(in: .whitespacesAndNewlines), !raw.isEmpty else {
            return (nil, "Dictionary word")
        }
        if raw.hasPrefix("("), let close = raw.firstIndex(of: ")") {
            let eff = String(raw[...close])
            let rest = raw[raw.index(after: close)...].trimmingCharacters(in: .whitespacesAndNewlines)
            return (eff, rest.isEmpty ? "Dictionary word" : rest)
        }
        return (nil, raw)
    }
}

// MARK: - Stack Lab View

enum StackDisplayFormat: String, CaseIterable {
    case all = "All Formats"
    case decimal = "Int64"
    case hex = "Hex"
    case float = "Float64"
}

struct StackLabView: View {
    @ObservedObject var model: StackLabModel
    var onRunInConsole: (String) -> Void
    var onOpenInEditor: (String, String) -> Void

    @State private var displayFormat: StackDisplayFormat = .all

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                presetAndSourceCard
                transportBar
                tokenRibbonCard
                if let preview = model.nextPreview {
                    xrayCard(preview)
                }
                visualStackCard
                vmStatusAndOutputCard
            }
            .padding(16)
        }
        .onDisappear {
            model.stopAutoPlay()
        }
    }

    private var presetAndSourceCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Expression / Program", systemImage: "sparkles.rectangle.stack")
                    .font(.subheadline.weight(.semibold))
                Spacer()
                Menu {
                    ForEach(StackLabModel.presets) { preset in
                        Button {
                            model.loadCode(preset.code)
                        } label: {
                            Text(preset.title)
                        }
                    }
                } label: {
                    Label("Presets", systemImage: "list.star")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }

            CodeTextEditor(text: $model.sourceCode)
                .frame(minHeight: 68, maxHeight: 110)
                .padding(6)
                .background(Color(uiColor: .systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(Color.secondary.opacity(0.25))
                )

            HStack(spacing: 6) {
                Button {
                    model.reparseCurrentSource()
                } label: {
                    Label("Load", systemImage: "arrow.clockwise")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)

                Spacer()

                Button {
                    onRunInConsole(model.sourceCode)
                } label: {
                    Label("Console", systemImage: "terminal")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)

                Button {
                    onOpenInEditor("stack-lab.sth", model.sourceCode)
                } label: {
                    Label("Editor", systemImage: "square.and.pencil")
                        .font(.caption)
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
            }
        }
        .padding(12)
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var transportBar: some View {
        HStack(spacing: 6) {
            Button {
                model.reset()
            } label: {
                Image(systemName: "backward.end.fill")
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(model.stepIndex == 0 && model.errorMessage == nil)
            .accessibilityLabel("Reset")

            Button {
                model.stepBackward()
            } label: {
                Image(systemName: "backward.frame.fill")
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(model.stepIndex == 0)
            .accessibilityLabel("Step Backward")

            Button {
                model.stepForward()
            } label: {
                Label("Step", systemImage: "forward.frame.fill")
                    .font(.caption.weight(.semibold))
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)
            .disabled(model.stepIndex >= model.tokens.count || model.errorMessage != nil)

            Button {
                model.toggleAutoPlay()
            } label: {
                Image(systemName: model.isPlaying ? "pause.fill" : "play.fill")
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(model.tokens.isEmpty)
            .accessibilityLabel(model.isPlaying ? "Pause" : "Auto-Play")

            Button {
                model.runAll()
            } label: {
                Image(systemName: "forward.end.fill")
            }
            .buttonStyle(.bordered)
            .controlSize(.small)
            .disabled(model.stepIndex >= model.tokens.count || model.errorMessage != nil)
            .accessibilityLabel("Run All")

            Spacer()

            Text("\(model.stepIndex)/\(model.tokens.count)")
                .font(.system(.caption, design: .monospaced).weight(.semibold))
                .foregroundColor(.secondary)
        }
    }

    private var tokenRibbonCard: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("EXECUTION STREAM (LEFT → RIGHT)")
                .font(.caption2.weight(.bold))
                .foregroundColor(.secondary)

            if model.tokens.isEmpty {
                Text("Enter Shmorth tokens above and tap 'Load into Stepper'.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            } else {
                ScrollViewReader { proxy in
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(Array(model.tokens.enumerated()), id: \.offset) { idx, tok in
                                let isDone = idx < model.stepIndex
                                let isCurrent = idx == model.stepIndex
                                HStack(spacing: 4) {
                                    if isDone {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 9, weight: .bold))
                                            .foregroundColor(.green)
                                    } else if isCurrent {
                                        Image(systemName: "arrowtriangle.right.fill")
                                            .font(.system(size: 9, weight: .bold))
                                    }
                                    Text(tok)
                                        .font(.system(.callout, design: .monospaced).weight(isCurrent ? .bold : .regular))
                                }
                                .padding(.horizontal, 10)
                                .padding(.vertical, 6)
                                .background(
                                    isCurrent
                                        ? Color.orange.opacity(0.24)
                                        : (isDone ? Color.green.opacity(0.12) : Color.secondary.opacity(0.12))
                                )
                                .foregroundColor(isCurrent ? .orange : (isDone ? .secondary : .primary))
                                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                                        .stroke(isCurrent ? Color.orange : Color.clear, lineWidth: 1.5)
                                )
                                .id(idx)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                    .onChange(of: model.stepIndex) { newIdx in
                        withAnimation(.easeOut(duration: 0.18)) {
                            proxy.scrollTo(min(newIdx, max(0, model.tokens.count - 1)), anchor: .center)
                        }
                    }
                }
            }
        }
        .padding(12)
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func xrayCard(_ preview: NextTokenPreview) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 6) {
                Text("NEXT:")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.orange)
                Text(preview.token)
                    .font(.system(.callout, design: .monospaced).weight(.bold))
                if preview.isImmediate {
                    Text("IMM")
                        .font(.system(.caption2, design: .monospaced).weight(.bold))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(Color.orange.opacity(0.2))
                        .foregroundColor(.orange)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                }
                Spacer()
                Text(preview.vocab)
                    .font(.system(.caption2, design: .monospaced).weight(.semibold))
                    .foregroundColor(.secondary)
            }
            if let effect = preview.stackEffect {
                Text(effect)
                    .font(.system(.caption, design: .monospaced).weight(.semibold))
                    .foregroundColor(.accentColor)
            }
            Text(preview.summary)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(12)
        .background(Color.orange.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var visualStackCard: some View {
        let delta = model.stack.count - model.previousDepth
        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("DATA STACK (\(model.stack.count) \(model.stack.count == 1 ? "CELL" : "CELLS"))")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.secondary)
                if model.stepIndex > 0 && delta != 0 {
                    Text(delta > 0 ? "+\(delta)" : "\(delta)")
                        .font(.system(.caption2, design: .monospaced).weight(.bold))
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background((delta > 0 ? Color.green : Color.blue).opacity(0.18))
                        .foregroundColor(delta > 0 ? .green : .blue)
                        .clipShape(Capsule())
                }
                Spacer()
                Picker("Format", selection: $displayFormat) {
                    ForEach(StackDisplayFormat.allCases, id: \.self) { fmt in
                        Text(fmt.rawValue).tag(fmt)
                    }
                }
                .pickerStyle(.menu)
                .controlSize(.mini)
            }

            if model.stack.isEmpty {
                HStack {
                    Spacer()
                    Label("Stack is empty (<0>)", systemImage: "tray")
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(.secondary)
                    Spacer()
                }
                .padding(.vertical, 14)
            } else {
                // Render Top of Stack at top of visual tray stack for intuitive cafeteria-tray mental model!
                VStack(spacing: 6) {
                    ForEach(Array(model.stack.enumerated().reversed()), id: \.offset) { idx, cellVal in
                        let isTOS = idx == model.stack.count - 1
                        let isNOS = idx == model.stack.count - 2
                        HStack(spacing: 10) {
                            Text("[\(idx)]")
                                .font(.system(.caption2, design: .monospaced))
                                .foregroundColor(.secondary)
                                .frame(width: 28, alignment: .leading)

                            Text(formatCellPrimary(cellVal))
                                .font(.system(.callout, design: .monospaced).weight(isTOS ? .bold : .medium))
                                .foregroundColor(isTOS ? .accentColor : .primary)

                            if displayFormat == .all {
                                Spacer()
                                Text(formatHex(cellVal))
                                    .font(.system(.caption2, design: .monospaced))
                                    .foregroundColor(.secondary)
                                Text("f:\(formatFloat(cellVal))")
                                    .font(.system(.caption2, design: .monospaced))
                                    .foregroundColor(.secondary)
                            } else {
                                Spacer()
                            }

                            if isTOS {
                                Text("TOS")
                                    .font(.system(.caption2, design: .monospaced).weight(.bold))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.accentColor)
                                    .foregroundColor(.white)
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                            } else if isNOS {
                                Text("NOS")
                                    .font(.system(.caption2, design: .monospaced).weight(.semibold))
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 2)
                                    .background(Color.secondary.opacity(0.2))
                                    .foregroundColor(.secondary)
                                    .clipShape(RoundedRectangle(cornerRadius: 4))
                            }
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .background(
                            isTOS
                                ? Color.accentColor.opacity(0.15)
                                : Color(uiColor: .systemBackground)
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                    }
                }
            }
        }
        .padding(12)
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var vmStatusAndOutputCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                statusPill(
                    label: model.isCompiling ? "STATE: COMPILE" : "STATE: INTERPRET",
                    color: model.isCompiling ? .orange : .green
                )
                statusPill(label: "BASE: \(model.base)", color: .blue)
                statusPill(label: "R-STACK: \(model.returnStackDepth)", color: .purple)
            }

            if !model.searchOrder.isEmpty {
                Text("Order: " + model.searchOrder.joined(separator: " → "))
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundColor(.secondary)
            }

            if let err = model.errorMessage {
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                    Text(err)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(.red)
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.red.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            if !model.outputLog.isEmpty {
                VStack(alignment: .leading, spacing: 3) {
                    Text("PRINTED OUTPUT")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(.secondary)
                    Text(model.outputLog)
                        .font(.system(.callout, design: .monospaced))
                        .textSelection(.enabled)
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(uiColor: .systemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .padding(12)
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private func statusPill(label: String, color: Color) -> some View {
        Text(label)
            .font(.system(.caption2, design: .monospaced).weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color.opacity(0.15))
            .foregroundColor(color)
            .clipShape(Capsule())
    }

    private func formatCellPrimary(_ val: Int64) -> String {
        switch displayFormat {
        case .all, .decimal:
            return String(val)
        case .hex:
            return formatHex(val)
        case .float:
            return formatFloat(val)
        }
    }

    private func formatHex(_ val: Int64) -> String {
        "0x" + String(UInt64(bitPattern: val), radix: 16, uppercase: true)
    }

    private func formatFloat(_ val: Int64) -> String {
        let dbl = Double(bitPattern: UInt64(bitPattern: val))
        if dbl.isNaN { return "NaN" }
        if dbl == 0 { return "0.0" }
        let absVal = abs(dbl)
        if absVal >= 1e-4 && absVal < 1e7 {
            return String(format: "%g", dbl)
        }
        return String(format: "%.3e", dbl)
    }
}

// MARK: - Guided Auto-Graded Challenges

struct ChallengeTestCase {
    let label: String
    let testScript: String
    let expectedStack: [Int64]
}

struct ShmorthChallenge: Identifiable {
    let id: String
    let number: Int
    let title: String
    let difficulty: String
    let chapterRef: String
    let prompt: String
    let starterCode: String
    let hint: String
    let tests: [ChallengeTestCase]
}

enum ShmorthChallengesCatalog {
    static let all: [ShmorthChallenge] = [
        ShmorthChallenge(
            id: "c01-rpn",
            number: 1,
            title: "RPN Warm-Up: Leave 42",
            difficulty: "Beginner",
            chapterRef: "Chapter 1",
            prompt: "Use Reverse Polish Notation to compute `(10 + 4) * 3` so that `42` is the only number left on the Data Stack.",
            starterCode: "\\ Compute (10 + 4) * 3 in RPN:\n10 4 ",
            hint: "Push `10` and `4`, add them with `+`, then push `3` and multiply with `*`.",
            tests: [
                ChallengeTestCase(label: "Leaves [42] on stack", testScript: "", expectedStack: [42])
            ]
        ),
        ShmorthChallenge(
            id: "c02-swap-sub",
            number: 2,
            title: "Order Matters: Reverse Subtract",
            difficulty: "Beginner",
            chapterRef: "Chapter 1",
            prompt: "Define `: REV-SUB ( a b -- b-a )` that subtracts the first number `a` from the top number `b` (for example, `3 10 REV-SUB` → `7`).",
            starterCode: ": REV-SUB ( a b -- b-a )\n    \n;\n",
            hint: "Flip `a` and `b` with `SWAP`, then run `-`!",
            tests: [
                ChallengeTestCase(label: "3 10 REV-SUB == 7", testScript: "3 10 REV-SUB", expectedStack: [7]),
                ChallengeTestCase(label: "20 5 REV-SUB == -15", testScript: "20 5 REV-SUB", expectedStack: [-15])
            ]
        ),
        ShmorthChallenge(
            id: "c03-square",
            number: 3,
            title: "Your First Word: SQUARE",
            difficulty: "Beginner",
            chapterRef: "Chapter 2",
            prompt: "Define `: SQUARE ( n -- n^2 )` that multiplies any integer by itself.",
            starterCode: ": SQUARE ( n -- n^2 )\n    \n;\n",
            hint: "Duplicate the top of stack with `DUP`, then multiply with `*`.",
            tests: [
                ChallengeTestCase(label: "6 SQUARE == 36", testScript: "6 SQUARE", expectedStack: [36]),
                ChallengeTestCase(label: "-5 SQUARE == 25", testScript: "-5 SQUARE", expectedStack: [25]),
                ChallengeTestCase(label: "0 SQUARE == 0", testScript: "0 SQUARE", expectedStack: [0])
            ]
        ),
        ShmorthChallenge(
            id: "c04-sum-sq",
            number: 4,
            title: "Factoring: Sum of Two Squares",
            difficulty: "Beginner",
            chapterRef: "Chapter 2",
            prompt: "Define `: SUM-SQ ( a b -- a^2+b^2 )` that returns the sum of the squares of two integers (e.g. `3 4 SUM-SQ` → `25`).",
            starterCode: ": SQUARE ( n -- n^2 ) DUP * ;\n\n: SUM-SQ ( a b -- a^2+b^2 )\n    \n;\n",
            hint: "Square `b` with `SQUARE`, `SWAP` `a` to the top, square `a` with `SQUARE`, and `+`!",
            tests: [
                ChallengeTestCase(label: "3 4 SUM-SQ == 25", testScript: "3 4 SUM-SQ", expectedStack: [25]),
                ChallengeTestCase(label: "5 12 SUM-SQ == 169", testScript: "5 12 SUM-SQ", expectedStack: [169])
            ]
        ),
        ShmorthChallenge(
            id: "c05-abs",
            number: 5,
            title: "Conditionals: MY-ABS",
            difficulty: "Beginner",
            chapterRef: "Chapter 2",
            prompt: "Without calling built-in `ABS`, define `: MY-ABS ( n -- |n| )` using `IF ... THEN` and `NEGATE`.",
            starterCode: ": MY-ABS ( n -- |n| )\n    \n;\n",
            hint: "`DUP 0< IF NEGATE THEN` — remember `IF` pops the flag produced by `0<`!",
            tests: [
                ChallengeTestCase(label: "-19 MY-ABS == 19", testScript: "-19 MY-ABS", expectedStack: [19]),
                ChallengeTestCase(label: "42 MY-ABS == 42", testScript: "42 MY-ABS", expectedStack: [42]),
                ChallengeTestCase(label: "0 MY-ABS == 0", testScript: "0 MY-ABS", expectedStack: [0])
            ]
        ),
        ShmorthChallenge(
            id: "c06-clamp",
            number: 6,
            title: "Range Clamping: CLAMP",
            difficulty: "Intermediate",
            chapterRef: "Chapter 2",
            prompt: "Define `: CLAMP ( val lo hi -- clamped )` that restricts `val` to the inclusive range `[lo, hi]`.",
            starterCode: ": CLAMP ( val lo hi -- clamped )\n    \n;\n",
            hint: "`ROT MIN MAX` rotates `val` to top, caps it at `hi` with `MIN`, then raises it to at least `lo` with `MAX`!",
            tests: [
                ChallengeTestCase(label: "-10 0 100 CLAMP == 0", testScript: "-10 0 100 CLAMP", expectedStack: [0]),
                ChallengeTestCase(label: "55 0 100 CLAMP == 55", testScript: "55 0 100 CLAMP", expectedStack: [55]),
                ChallengeTestCase(label: "250 0 100 CLAMP == 100", testScript: "250 0 100 CLAMP", expectedStack: [100])
            ]
        ),
        ShmorthChallenge(
            id: "c07-fact",
            number: 7,
            title: "Counted Loops: Factorial",
            difficulty: "Intermediate",
            chapterRef: "Chapter 2",
            prompt: "Define `: FACT ( n -- n! )` that returns $n!$ for any $n \\ge 0$ (remember $0! = 1$ and $5! = 120$).",
            starterCode: ": FACT ( n -- n! )\n    \n;\n",
            hint: "Handle `DUP 1 <= IF DROP 1 EXIT THEN`, or use `1 SWAP 1+ 1 ?DO I * LOOP` — wait: test `0 FACT`!",
            tests: [
                ChallengeTestCase(label: "0 FACT == 1", testScript: "0 FACT", expectedStack: [1]),
                ChallengeTestCase(label: "1 FACT == 1", testScript: "1 FACT", expectedStack: [1]),
                ChallengeTestCase(label: "5 FACT == 120", testScript: "5 FACT", expectedStack: [120]),
                ChallengeTestCase(label: "6 FACT == 720", testScript: "6 FACT", expectedStack: [720])
            ]
        ),
        ShmorthChallenge(
            id: "c08-gcd",
            number: 8,
            title: "Indefinite Loops: Euclid's GCD",
            difficulty: "Intermediate",
            chapterRef: "Chapter 2",
            prompt: "Define `: GCD ( a b -- gcd )` using `BEGIN ... WHILE ... REPEAT` and `MOD`.",
            starterCode: ": GCD ( a b -- gcd )\n    \n;\n",
            hint: "`BEGIN DUP 0<> WHILE TUCK MOD REPEAT DROP`",
            tests: [
                ChallengeTestCase(label: "48 18 GCD == 6", testScript: "48 18 GCD", expectedStack: [6]),
                ChallengeTestCase(label: "100 25 GCD == 25", testScript: "100 25 GCD", expectedStack: [25]),
                ChallengeTestCase(label: "17 13 GCD == 1", testScript: "17 13 GCD", expectedStack: [1])
            ]
        ),
        ShmorthChallenge(
            id: "c09-rstack",
            number: 9,
            title: "Return Stack: Linear Equation",
            difficulty: "Intermediate",
            chapterRef: "Chapter 2",
            prompt: "Define `: LINEAR ( a b x -- a*x+b )` using `>R` and `R>` to park `b` temporarily on the Return Stack.",
            starterCode: ": LINEAR ( a b x -- a*x+b )\n    \n;\n",
            hint: "`SWAP >R` moves `b` to the Return Stack leaving `( a x )`; `*` computes `a*x`; `R> +` adds `b`!",
            tests: [
                ChallengeTestCase(label: "3 10 5 LINEAR == 25", testScript: "3 10 5 LINEAR", expectedStack: [25]),
                ChallengeTestCase(label: "4 -2 7 LINEAR == 26", testScript: "4 -2 7 LINEAR", expectedStack: [26])
            ]
        ),
        ShmorthChallenge(
            id: "c10-create-does",
            number: 10,
            title: "Metaprogramming: ADDER Factory",
            difficulty: "Advanced",
            chapterRef: "Chapter 4",
            prompt: "Use `CREATE` and `DOES>` to define `: ADDER ( k \"name\" -- )` that creates new adder words, then define `10 ADDER +10`.",
            starterCode: ": ADDER ( k \"name\" -- )\n    CREATE ,\n    DOES> \n;\n\n10 ADDER +10\n",
            hint: "When `+10` runs, `DOES>` receives `( x addr )` where `addr` holds `10`. Fetch and add: `DOES> @ + ;`!",
            tests: [
                ChallengeTestCase(label: "5 +10 == 15", testScript: "5 +10", expectedStack: [15]),
                ChallengeTestCase(label: "100 ADDER +100 -> 23 +100 == 123", testScript: "100 ADDER +100 23 +100", expectedStack: [123])
            ]
        ),
        ShmorthChallenge(
            id: "c11-float-hypot",
            number: 11,
            title: "64-Bit Floats: Integer Hypotenuse",
            difficulty: "Advanced",
            chapterRef: "Chapter 3",
            prompt: "Using `ALSO FLOAT`, define `: HYPOT-INT ( a b -- c )` that computes $\\lfloor\\sqrt{a^2 + b^2}\\rfloor$ as an integer (`3 4 HYPOT-INT` → `5`).",
            starterCode: "ALSO FLOAT\n: HYPOT-INT ( a b -- c )\n    \n;\nPREVIOUS\n",
            hint: "Compute `DUP * SWAP DUP * +`, convert to float with `S>F`, take `FSQRT`, and convert back with `F>S`!",
            tests: [
                ChallengeTestCase(label: "3 4 HYPOT-INT == 5", testScript: "3 4 HYPOT-INT", expectedStack: [5]),
                ChallengeTestCase(label: "5 12 HYPOT-INT == 13", testScript: "5 12 HYPOT-INT", expectedStack: [13])
            ]
        ),
        ShmorthChallenge(
            id: "c12-vocab",
            number: 12,
            title: "Vocabularies: Isolated Namespace",
            difficulty: "Advanced",
            chapterRef: "Chapter 4",
            prompt: "Create a vocabulary `THERMO` containing `: C->F ( c -- f ) 9 * 5 / 32 + ;`, then pop `THERMO` off the search order so `C->F` is only visible via `ALSO THERMO`.",
            starterCode: "VOCABULARY THERMO\nALSO THERMO DEFINITIONS\n\n\\ Define C->F here, then restore PREVIOUS DEFINITIONS:\n",
            hint: "Define `: C->F 9 * 5 / 32 + ;`, then run `PREVIOUS DEFINITIONS` so `THERMO` is popped off the search order!",
            tests: [
                ChallengeTestCase(label: "0 C->F == 32 via ALSO THERMO", testScript: "ALSO THERMO 0 C->F PREVIOUS", expectedStack: [32]),
                ChallengeTestCase(label: "100 C->F == 212 via ALSO THERMO", testScript: "ALSO THERMO 100 C->F PREVIOUS", expectedStack: [212])
            ]
        )
    ]
}

struct ChallengeEvalOutcome {
    let passedAll: Bool
    let caseResults: [(label: String, passed: Bool, detail: String)]
    let compileError: String?
}

enum ChallengeGrader {
    @MainActor
    static func grade(_ challenge: ShmorthChallenge, userCode: String) -> ChallengeEvalOutcome {
        var results: [(String, Bool, String)] = []

        for tc in challenge.tests {
            do {
                let vm = try ShmorthVM(registerBuiltins: true)
                try vm.eval("VOCABULARY USER ALSO USER DEFINITIONS")
                _ = try vm.evalCapturingOutput(userCode)
                if !tc.testScript.isEmpty {
                    try vm.eval("CLEAR")
                    _ = try vm.evalCapturingOutput(tc.testScript)
                }
                let actual = vm.stack
                let ok = actual == tc.expectedStack
                let detail = ok
                    ? "Stack: \(actual)"
                    : "Expected \(tc.expectedStack), got \(actual)"
                results.append((tc.label, ok, detail))
            } catch let err as ShmorthError {
                return ChallengeEvalOutcome(
                    passedAll: false,
                    caseResults: results,
                    compileError: err.description
                )
            } catch {
                return ChallengeEvalOutcome(
                    passedAll: false,
                    caseResults: results,
                    compileError: error.localizedDescription
                )
            }
        }

        return ChallengeEvalOutcome(
            passedAll: results.allSatisfy(\.1),
            caseResults: results,
            compileError: nil
        )
    }
}

struct ChallengesListView: View {
    @AppStorage("shmorthCompletedChallenges") private var completedRaw: String = ""
    var onStepInLab: (String) -> Void

    @State private var selectedChallenge: ShmorthChallenge?

    private var completedIDs: Set<String> {
        Set(completedRaw.split(separator: ",").map(String.init))
    }

    private func markCompleted(_ id: String) {
        var set = completedIDs
        set.insert(id)
        completedRaw = set.sorted().joined(separator: ",")
    }

    var body: some View {
        if let challenge = selectedChallenge {
            ChallengeDetailView(
                challenge: challenge,
                isCompleted: completedIDs.contains(challenge.id),
                onBack: { selectedChallenge = nil },
                onMarkCompleted: { markCompleted(challenge.id) },
                onStepInLab: onStepInLab
            )
        } else {
            List {
                Section {
                    ForEach(ShmorthChallengesCatalog.all) { ch in
                        let done = completedIDs.contains(ch.id)
                        Button {
                            selectedChallenge = ch
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: done ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundColor(done ? .green : .secondary)

                                VStack(alignment: .leading, spacing: 3) {
                                    HStack(spacing: 6) {
                                        Text("\(ch.number). \(ch.title)")
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundColor(.primary)
                                    }
                                    HStack(spacing: 8) {
                                        Text(ch.difficulty)
                                            .font(.system(.caption2, design: .monospaced).weight(.semibold))
                                            .foregroundColor(difficultyColor(ch.difficulty))
                                        Text("· \(ch.chapterRef)")
                                            .font(.caption2)
                                            .foregroundColor(.secondary)
                                    }
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.semibold))
                                    .foregroundColor(.secondary)
                            }
                            .padding(.vertical, 3)
                        }
                        .buttonStyle(.plain)
                    }
                } header: {
                    HStack {
                        Text("HANDS-ON CHALLENGES")
                        Spacer()
                        Text("\(completedIDs.count) / \(ShmorthChallengesCatalog.all.count) Solved")
                            .foregroundColor(.accentColor)
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
    }

    private func difficultyColor(_ diff: String) -> Color {
        switch diff {
        case "Beginner": return .green
        case "Intermediate": return .orange
        default: return .purple
        }
    }
}

private struct ChallengeDetailView: View {
    let challenge: ShmorthChallenge
    let isCompleted: Bool
    var onBack: () -> Void
    var onMarkCompleted: () -> Void
    var onStepInLab: (String) -> Void

    @State private var code: String = ""
    @State private var showHint = false
    @State private var outcome: ChallengeEvalOutcome?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Button(action: onBack) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("All Challenges")
                        }
                        .font(.subheadline)
                    }
                    Spacer()
                    if isCompleted {
                        Label("Solved", systemImage: "checkmark.seal.fill")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.green)
                    }
                }

                Text("Challenge \(challenge.number): \(challenge.title)")
                    .font(.title3.weight(.bold))

                if let attr = try? AttributedString(markdown: challenge.prompt) {
                    Text(attr).font(.body)
                } else {
                    Text(challenge.prompt).font(.body)
                }

                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("YOUR SOLUTION")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(.secondary)
                        Spacer()
                        Button("Reset Starter") {
                            code = challenge.starterCode
                            outcome = nil
                        }
                        .font(.caption)
                    }

                    CodeTextEditor(text: $code)
                        .frame(minHeight: 130)
                        .padding(8)
                        .background(Color(uiColor: .secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }

                HStack(spacing: 8) {
                    Button {
                        let res = ChallengeGrader.grade(challenge, userCode: code)
                        outcome = res
                        if res.passedAll {
                            onMarkCompleted()
                        }
                    } label: {
                        Label("Check Solution", systemImage: "checkmark.circle.fill")
                            .font(.subheadline.weight(.semibold))
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)

                    Button {
                        let firstTest = challenge.tests.first?.testScript ?? ""
                        let combined = firstTest.isEmpty ? code : "\(code)\n\(firstTest)"
                        onStepInLab(combined)
                    } label: {
                        Label("Step in Lab", systemImage: "forward.frame")
                            .font(.subheadline)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)

                    Spacer()
                }

                DisclosureGroup("Need a Hint?", isExpanded: $showHint) {
                    if let attr = try? AttributedString(markdown: challenge.hint) {
                        Text(attr)
                            .font(.callout)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    } else {
                        Text(challenge.hint)
                            .font(.callout)
                            .foregroundColor(.secondary)
                            .padding(.top, 4)
                    }
                }
                .padding(12)
                .background(Color(uiColor: .secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                if let outcome {
                    outcomeCard(outcome)
                }
            }
            .padding(16)
        }
        .onAppear {
            if code.isEmpty {
                code = challenge.starterCode
            }
        }
    }

    private func outcomeCard(_ out: ChallengeEvalOutcome) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: out.passedAll ? "party.popper.fill" : "xmark.octagon.fill")
                    .foregroundColor(out.passedAll ? .green : .red)
                Text(out.passedAll ? "All Tests Passed!" : "Keep Trying")
                    .font(.headline)
                    .foregroundColor(out.passedAll ? .green : .red)
            }

            if let err = out.compileError {
                Text("VM Error: \(err)")
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(.red)
            }

            ForEach(Array(out.caseResults.enumerated()), id: \.offset) { _, row in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: row.passed ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(row.passed ? .green : .red)
                        .font(.caption)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(row.label)
                            .font(.system(.caption, design: .monospaced).weight(.semibold))
                        Text(row.detail)
                            .font(.system(.caption2, design: .monospaced))
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background((out.passedAll ? Color.green : Color.red).opacity(0.1))
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
    }
}
