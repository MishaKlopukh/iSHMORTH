import SwiftUI

struct DocWord: Identifiable, Equatable {
    let id: String
    let name: String
    let vocab: String
    let stackEffect: String?
    let summary: String
    let isImmediate: Bool
}

struct DocVocab: Identifiable, Equatable {
    let id: String
    let name: String
    let words: [DocWord]
    var searchOrderIndex: Int? = nil
}

struct DocsLookupRequest: Identifiable, Equatable {
    let id = UUID()
    let query: String
    let autoInspectMatch: Bool
}

struct DocsSheet: View {
    @ObservedObject var session: ShmorthSession
    var initialSearchText: String = ""
    var autoInspectInitialMatch: Bool = false
    var onInsertWord: (String) -> Void
    var onOpenInBook: ((String, String) -> Void)? = nil
    var onClose: (() -> Void)? = nil

    @Environment(\.dismiss) private var dismiss
    @State private var vocabs: [DocVocab] = []
    @State private var selectedVocab: String?
    @State private var searchText: String
    @State private var inspectedWord: (word: DocWord, orderIndex: Int?)? = nil

    init(
        session: ShmorthSession,
        initialSearchText: String = "",
        autoInspectInitialMatch: Bool = false,
        onInsertWord: @escaping (String) -> Void,
        onOpenInBook: ((String, String) -> Void)? = nil,
        onClose: (() -> Void)? = nil
    ) {
        self.session = session
        self.initialSearchText = initialSearchText
        self.autoInspectInitialMatch = autoInspectInitialMatch
        self.onInsertWord = onInsertWord
        self.onOpenInBook = onOpenInBook
        self.onClose = onClose
        self._searchText = State(initialValue: initialSearchText)
    }

    private func closeSheet() {
        onClose?()
        dismiss()
    }

    private var filteredVocabs: [DocVocab] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return vocabs.compactMap { vocab in
            if let selectedVocab, vocab.name != selectedVocab {
                return nil
            }
            guard !query.isEmpty else { return vocab }
            if vocab.name.lowercased().contains(query) {
                return vocab
            }
            let matching = vocab.words.filter { word in
                word.name.lowercased().contains(query)
                    || word.summary.lowercased().contains(query)
                    || (word.stackEffect?.lowercased().contains(query) ?? false)
            }
            guard !matching.isEmpty else { return nil }
            return DocVocab(
                id: vocab.id,
                name: vocab.name,
                words: matching,
                searchOrderIndex: vocab.searchOrderIndex
            )
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            headerBar
            Divider()
            if let inspected = inspectedWord {
                DocWordDetailView(
                    word: inspected.word,
                    searchOrderIndex: inspected.orderIndex,
                    onInsert: { text in
                        onInsertWord(text)
                        closeSheet()
                    },
                    onOpenBook: {
                        let vocab = inspected.word.vocab
                        let name = inspected.word.name
                        closeSheet()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                            onOpenInBook?(vocab, name)
                        }
                    }
                )
            } else {
                searchBar
                Divider()
                vocabFilterBar
                Divider()
                if filteredVocabs.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "magnifyingglass")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("No matching words")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(filteredVocabs) { vocab in
                            Section {
                                ForEach(vocab.words) { word in
                                    HStack(spacing: 8) {
                                        Button {
                                            inspectedWord = (word, vocab.searchOrderIndex)
                                        } label: {
                                            DocWordRow(word: word)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                                .contentShape(Rectangle())
                                        }
                                        .buttonStyle(.plain)

                                        Button {
                                            onInsertWord(word.name)
                                            closeSheet()
                                        } label: {
                                            Image(systemName: "plus.circle")
                                                .font(.callout)
                                                .foregroundColor(.accentColor)
                                                .padding(4)
                                        }
                                        .buttonStyle(.plain)
                                        .accessibilityLabel("Insert \(word.name)")
                                    }
                                    .contextMenu {
                                        Button {
                                            inspectedWord = (word, vocab.searchOrderIndex)
                                        } label: {
                                            Label("Inspect Stack Diagram", systemImage: "info.circle")
                                        }
                                        Button {
                                            onInsertWord(word.name)
                                            closeSheet()
                                        } label: {
                                            Label("Insert Word", systemImage: "arrow.uturn.left")
                                        }
                                        if vocab.searchOrderIndex == nil {
                                            Button {
                                                onInsertWord("ALSO \(vocab.name) \(word.name)")
                                                closeSheet()
                                            } label: {
                                                Label("Insert ALSO \(vocab.name) + Word", systemImage: "sparkles")
                                            }
                                        }
                                        Button {
                                            UIPasteboard.general.string = word.name
                                        } label: {
                                            Label("Copy Name", systemImage: "doc.on.doc")
                                        }
                                    }
                                }
                            } header: {
                                HStack {
                                    Text(vocab.name)
                                        .font(.system(.caption, design: .monospaced).weight(.semibold))
                                    if let orderIndex = vocab.searchOrderIndex {
                                        Text("ACTIVE #\(orderIndex + 1)")
                                            .font(.system(.caption2, design: .monospaced).weight(.semibold))
                                            .foregroundColor(.accentColor)
                                    } else {
                                        Text("ALSO \(vocab.name)")
                                            .font(.system(.caption2, design: .monospaced))
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Text("\(vocab.words.count)")
                                        .font(.system(.caption2, design: .monospaced))
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                    }
                    .listStyle(.insetGrouped)
                }
            }
        }
        .onAppear {
            let loaded = session.loadDocumentation()
            vocabs = loaded
            applyInitialLookup(in: loaded)
        }
        .onChange(of: initialSearchText) { newQuery in
            searchText = newQuery
            if !newQuery.isEmpty {
                applyInitialLookup(in: vocabs)
            }
        }
    }

    private func applyInitialLookup(in allVocabs: [DocVocab]) {
        let target = initialSearchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !target.isEmpty else { return }
        searchText = target
        guard autoInspectInitialMatch else { return }

        var exactMatches: [(word: DocWord, orderIndex: Int?)] = []
        for vocab in allVocabs {
            for word in vocab.words where word.name.caseInsensitiveCompare(target) == .orderedSame {
                exactMatches.append((word, vocab.searchOrderIndex))
            }
        }
        // Prefer the active search-order match (what Shmorth actually resolves right now!)
        let best = exactMatches
            .sorted { a, b in
                switch (a.orderIndex, b.orderIndex) {
                case (let ia?, let ib?): return ia < ib
                case (_?, nil): return true
                case (nil, _?): return false
                case (nil, nil): return a.word.vocab < b.word.vocab
                }
            }
            .first
        if let best {
            inspectedWord = best
        }
    }

    private var headerBar: some View {
        HStack {
            if inspectedWord != nil {
                Button {
                    inspectedWord = nil
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Dictionary")
                    }
                }
            } else {
                Button("Close") {
                    closeSheet()
                }
            }
            Spacer()
            Text(inspectedWord?.word.name ?? "Dictionary")
                .font(.headline)
            Spacer()
            if inspectedWord != nil {
                Button("Close") {
                    closeSheet()
                }
            } else {
                Button("Close") {}
                    .opacity(0)
                    .disabled(true)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(uiColor: .secondarySystemBackground))
    }

    private var searchBar: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            TextField("Search words, stack effects, or docs", text: $searchText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(uiColor: .systemBackground))
    }

    private var vocabFilterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                filterChip(title: "ALL", isSelected: selectedVocab == nil) {
                    selectedVocab = nil
                }
                ForEach(vocabs) { vocab in
                    filterChip(title: vocab.name, isSelected: selectedVocab == vocab.name) {
                        selectedVocab = selectedVocab == vocab.name ? nil : vocab.name
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .background(Color(uiColor: .secondarySystemBackground))
    }

    private func filterChip(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(.caption2, design: .monospaced).weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(isSelected ? Color.accentColor : Color.secondary.opacity(0.14))
                .foregroundColor(isSelected ? .white : .primary)
                .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

private struct DocWordRow: View {
    let word: DocWord

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Text(word.name)
                    .font(.system(.callout, design: .monospaced).weight(.semibold))
                    .foregroundColor(.primary)

                if word.isImmediate {
                    Text("IMM")
                        .font(.system(.caption2, design: .monospaced).weight(.bold))
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1)
                        .background(Color.orange.opacity(0.2))
                        .foregroundColor(.orange)
                        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
                }

                if let stackEffect = word.stackEffect {
                    Text(stackEffect)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(.accentColor)
                }
            }

            Text(word.summary)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 2)
    }
}

// MARK: - Word Detail & Visual Stack-Effect Teaching Card

private struct DocWordDetailView: View {
    let word: DocWord
    let searchOrderIndex: Int?
    var onInsert: (String) -> Void
    var onOpenBook: () -> Void

    private var parsedEffect: (inputs: [String], outputs: [String])? {
        guard let raw = word.stackEffect else { return nil }
        let inner = raw.trimmingCharacters(in: CharacterSet(charactersIn: "() "))
        let parts = inner.components(separatedBy: "--")
        guard parts.count == 2 else { return nil }
        let ins = parts[0].split(whereSeparator: \.isWhitespace).map(String.init)
        let outs = parts[1].split(whereSeparator: \.isWhitespace).map(String.init)
        return (ins, outs)
    }

    private var legendEntries: [(token: String, explanation: String)] {
        guard let eff = parsedEffect else { return [] }
        var seen: Set<String> = []
        var items: [(String, String)] = []
        for tok in eff.inputs + eff.outputs {
            let clean = tok.lowercased()
            guard !seen.contains(clean), let desc = Self.describeParam(tok) else { continue }
            seen.insert(clean)
            items.append((tok, desc))
        }
        return items
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                // Header card
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Text(word.name)
                            .font(.system(.title2, design: .monospaced).weight(.bold))
                        Spacer()
                        Text(word.vocab)
                            .font(.system(.caption, design: .monospaced).weight(.bold))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(Color.accentColor.opacity(0.16))
                            .foregroundColor(.accentColor)
                            .clipShape(Capsule())
                    }

                    Text(word.summary)
                        .font(.body)

                    if let orderIdx = searchOrderIndex {
                        Label("Active in search order (priority #\(orderIdx + 1)) — ready to call directly.", systemImage: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundColor(.green)
                    } else {
                        Label("Not currently in search order. Run `ALSO \(word.vocab)` before calling `\(word.name)`.", systemImage: "exclamationmark.triangle.fill")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }

                    if word.isImmediate {
                        Label("Immediate Word (F_IMM): Executes immediately even while compiling inside `: ... ;`.", systemImage: "bolt.fill")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                }
                .padding(14)
                .background(Color(uiColor: .secondarySystemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                // Visual Stack Diagram
                if let eff = parsedEffect {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("VISUAL STACK EFFECT (RIGHTMOST = TOP OF STACK)")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(.secondary)

                        HStack(spacing: 10) {
                            stackColumn(title: "CONSUMES (BEFORE)", items: eff.inputs, tint: .blue)
                            Image(systemName: "arrow.right.circle.fill")
                                .font(.title3)
                                .foregroundColor(.accentColor)
                            stackColumn(title: "PRODUCES (AFTER)", items: eff.outputs, tint: .green)
                        }

                        if !legendEntries.isEmpty {
                            Divider()
                            VStack(alignment: .leading, spacing: 4) {
                                Text("PARAMETER TYPES")
                                    .font(.caption2.weight(.bold))
                                    .foregroundColor(.secondary)
                                ForEach(Array(legendEntries.enumerated()), id: \.offset) { _, item in
                                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                                        Text(item.token)
                                            .font(.system(.caption, design: .monospaced).weight(.bold))
                                            .foregroundColor(.accentColor)
                                            .frame(minWidth: 56, alignment: .leading)
                                        Text(item.explanation)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                }
                            }
                        }
                    }
                    .padding(14)
                    .background(Color(uiColor: .secondarySystemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }

                // Compact Actions
                HStack(spacing: 8) {
                    Button {
                        onInsert(word.name)
                    } label: {
                        Label("Insert", systemImage: "plus")
                            .fontWeight(.semibold)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)

                    if searchOrderIndex == nil {
                        Button {
                            onInsert("ALSO \(word.vocab) \(word.name)")
                        } label: {
                            Label("ALSO + Word", systemImage: "sparkles")
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }

                    Button(action: onOpenBook) {
                        Label("Book Chapter", systemImage: "book.closed")
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                }
            }
            .padding(16)
        }
    }

    private func stackColumn(title: String, items: [String], tint: Color) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(.secondary)

            if items.isEmpty {
                Text("(none)")
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(.secondary)
                    .padding(.vertical, 6)
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(Array(items.enumerated()), id: \.offset) { idx, item in
                            let isTop = idx == items.count - 1
                            Text(isTop ? "\(item) ↑" : item)
                                .font(.system(.caption, design: .monospaced).weight(isTop ? .bold : .medium))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 5)
                                .background(tint.opacity(isTop ? 0.22 : 0.1))
                                .foregroundColor(isTop ? tint : .primary)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(Color(uiColor: .systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
    }

    private static func describeParam(_ raw: String) -> String? {
        if raw.hasPrefix("\"") {
            return "Parsed inline from source text right after the word (not popped from stack)."
        }
        let lower = raw.lowercased()
        switch lower {
        case "n", "lo", "hi", "idx", "cnt", "min", "max", "port", "bytes", "off", "step":
            return "Signed 64-bit integer cell (`Int64`)."
        case "x", "y", "z", "a", "b", "x1", "x2", "val":
            return "Any 64-bit stack cell (integer, pointer, or bit-cast float)."
        case "flag":
            return "Boolean flag (`-1` = canonical true, `0` = false; any non-zero cell is truthy)."
        case "r", "f", "r1", "r2", "fval", "fmin", "fmax", "fsec", "ftotal", "fx", "fy", "fw", "fh",
             "fx1", "fy1", "fx2", "fy2", "fcx", "fcy", "fr", "fwidth", "fsize", "fpoints", "falpha",
             "fdegrees", "fscale", "fradius", "flat", "flon", "fspan", "ftimestamp", "fstartts", "fdurationmin", "fvol":
            return "64-bit IEEE-754 floating-point `double` (create via `S>F` or `STRREAL` in `ALSO FLOAT`)."
        case "cstr", "str", "s1", "s2", "key", "title", "label", "url", "path", "sql", "html",
             "script", "pattern", "placeholder", "sf-symbol", "color", "hex", "kind", "csvoptions",
             "action", "callbackaction", "body", "message", "name", "selname", "classname", "fmt":
            return "Pointer to NUL-terminated UTF-8 string (create via `S\" ...\"` in `ALSO STRING`)."
        case "addr", "ptr", "buf", "dst", "src", "base":
            return "64-bit memory address (`VARIABLE`, `CREATE ... ALLOT`, or `ARRAY ALLOC`)."
        case "xt":
            return "Execution token (`word *` pointer obtained via `' WORD`, `['] WORD`, or `:NONAME ... ;`; `0` = none/clear)."
        case "id":
            return "64-bit integer widget/timer ID returned when creating a `UI` node or `TIMER`."
        case "handle", "arrayhandle", "dicthandle", "valhandle", "reshandle", "elemhandle":
            return "Retained Objective-C object handle managed by `OBJC` (`0` = `nil`; free with `RELEASE`)."
        case "fp":
            return "C `FILE *` stream pointer returned by `FILEIO FOPEN`."
        case "fd":
            return "POSIX file or socket descriptor integer."
        case "blk", "src-blk", "dst-blk", "blk'":
            return "Bounds-checked heap block handle allocated by `BLOCK BLK-NEW`."
        default:
            return nil
        }
    }
}
