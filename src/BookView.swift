import SwiftUI

// MARK: - Rich Book Document Model & Parser

enum BookCalloutKind: String {
    case note = "NOTE"
    case tip = "TIP"
    case important = "IMPORTANT"
    case warning = "WARNING"
    case caution = "CAUTION"
    case quote = "QUOTE"

    var icon: String {
        switch self {
        case .note: return "info.circle.fill"
        case .tip: return "lightbulb.fill"
        case .important: return "star.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .caution: return "flame.fill"
        case .quote: return "text.quote"
        }
    }

    var color: Color {
        switch self {
        case .note: return .blue
        case .tip: return .green
        case .important: return .purple
        case .warning: return .orange
        case .caution: return .red
        case .quote: return .secondary
        }
    }
}

struct BookSectionAnchor: Identifiable {
    let id: UUID
    let level: Int
    let title: String
}

enum BookBlock: Identifiable {
    case heading(id: UUID, level: Int, text: String)
    case prose(id: UUID, text: String)
    case listItem(id: UUID, bullet: String, indent: Int, text: String)
    case callout(id: UUID, kind: BookCalloutKind, body: String)
    case table(id: UUID, headers: [String], rows: [[String]])
    case code(id: UUID, language: String, source: String)
    case divider(id: UUID)

    var id: UUID {
        switch self {
        case .heading(let id, _, _),
             .prose(let id, _),
             .listItem(let id, _, _, _),
             .callout(let id, _, _),
             .table(let id, _, _),
             .code(let id, _, _),
             .divider(let id):
            return id
        }
    }
}

struct BookChapter: Identifiable {
    let id: String
    let number: Int
    let partTitle: String
    let title: String
    let subtitle: String
    let filename: String
    let blocks: [BookBlock]
    let sections: [BookSectionAnchor]
    let rawSearchText: String
}

enum BookLoader {
    static func partTitle(for chapterNumber: Int) -> String {
        switch chapterNumber {
        case 0:
            return "Overview & Reading Guide"
        case 1...4:
            return "Part I — Learning Shmorth from Zero"
        case 5:
            return "Part II — The iSHMORTH IDE & Ecosystem"
        case 6...9:
            return "Part III — Building Complete Native iOS Apps"
        case 10...11:
            return "Part IV — System Architecture & Extending Shmorth"
        default:
            return "Part V — Complete Word & API Reference"
        }
    }

    static func chapterFilename(forVocabulary vocab: String) -> String {
        switch vocab.uppercased() {
        case "UI":
            return "13-reference-ui-and-visual-vocabularies.md"
        case "CANVAS", "CHART", "MAP", "WEB":
            return "13-reference-ui-and-visual-vocabularies.md"
        case "FORTH", "VOCABULARY", "USER", "CONIO", "FILEIO", "FLOAT", "STRING",
             "ARRAY", "BLOCK", "DEBUG", "DECOMP", "THREADS", "ASYNC", "RAND",
             "REGEX", "HTTP", "JSON", "SYSTEM", "DL":
            return "12-reference-core-and-std-modules.md"
        default:
            return "14-reference-ios-and-objc-vocabularies.md"
        }
    }

    static func loadBundledBook() -> [BookChapter] {
        let urls = Bundle.main.urls(forResourcesWithExtension: "md", subdirectory: "Book") ?? []
        return urls
            .compactMap { url -> BookChapter? in
                guard let raw = try? String(contentsOf: url, encoding: .utf8) else { return nil }
                return parseChapter(markdown: raw, filename: url.lastPathComponent)
            }
            .sorted { a, b in
                if a.number != b.number { return a.number < b.number }
                return a.filename < b.filename
            }
    }

    static func parseChapter(markdown: String, filename: String) -> BookChapter {
        let lines = markdown.components(separatedBy: .newlines)
        let baseName = (filename as NSString).deletingPathExtension
        let number: Int = {
            if baseName.uppercased() == "README" { return 0 }
            return baseName.split(separator: "-").first.flatMap { Int($0) } ?? 99
        }()

        var title = baseName
        var subtitle = ""
        var blocks: [BookBlock] = []
        var sections: [BookSectionAnchor] = []
        var proseBuffer: [String] = []
        var quoteBuffer: [String] = []
        var tableBuffer: [String] = []

        var inCodeFence = false
        var codeLang = ""
        var codeLines: [String] = []

        func flushProse() {
            let joined = proseBuffer.joined(separator: " ")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !joined.isEmpty {
                blocks.append(.prose(id: UUID(), text: joined))
            }
            proseBuffer.removeAll()
        }

        func flushQuote() {
            guard !quoteBuffer.isEmpty else { return }
            var kind: BookCalloutKind = .quote
            var bodyLines = quoteBuffer
            let first = bodyLines[0].trimmingCharacters(in: .whitespaces)
            for candidate in [BookCalloutKind.note, .tip, .important, .warning, .caution] {
                let tag = "[!\(candidate.rawValue)]"
                if first.uppercased().hasPrefix(tag) {
                    kind = candidate
                    let rest = String(first.dropFirst(tag.count)).trimmingCharacters(in: .whitespaces)
                    if rest.isEmpty {
                        bodyLines.removeFirst()
                    } else {
                        bodyLines[0] = rest
                    }
                    break
                }
            }
            let body = bodyLines.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
            if !body.isEmpty {
                blocks.append(.callout(id: UUID(), kind: kind, body: body))
            }
            quoteBuffer.removeAll()
        }

        func splitTableCells(_ row: String) -> [String] {
            var trimmed = row.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("|") { trimmed.removeFirst() }
            if trimmed.hasSuffix("|") { trimmed.removeLast() }

            var cells: [String] = []
            var cur = ""
            var iterator = trimmed.makeIterator()
            while let ch = iterator.next() {
                if ch == "\\", let next = iterator.next() {
                    if next == "|" {
                        cur.append("|")
                    } else {
                        cur.append("\\")
                        cur.append(next)
                    }
                } else if ch == "|" {
                    cells.append(cur.trimmingCharacters(in: .whitespaces))
                    cur = ""
                } else {
                    cur.append(ch)
                }
            }
            cells.append(cur.trimmingCharacters(in: .whitespaces))
            return cells
        }

        func flushTable() {
            guard !tableBuffer.isEmpty else { return }
            let parsedRows = tableBuffer.map(splitTableCells)
            tableBuffer.removeAll()
            guard let headers = parsedRows.first, !headers.isEmpty else { return }
            var dataRows: [[String]] = []
            for (idx, row) in parsedRows.dropFirst().enumerated() {
                if idx == 0 && row.allSatisfy({ $0.allSatisfy { $0 == "-" || $0 == ":" || $0 == " " } }) {
                    continue
                }
                var padded = row
                while padded.count < headers.count { padded.append("") }
                if padded.count > headers.count { padded = Array(padded.prefix(headers.count)) }
                dataRows.append(padded)
            }
            blocks.append(.table(id: UUID(), headers: headers, rows: dataRows))
        }

        func flushAllPending() {
            flushProse()
            flushQuote()
            flushTable()
        }

        for line in lines {
            if inCodeFence {
                if line.trimmingCharacters(in: .whitespaces).hasPrefix("```") {
                    let source = codeLines.joined(separator: "\n").trimmingCharacters(in: .newlines)
                    blocks.append(.code(id: UUID(), language: codeLang, source: source))
                    inCodeFence = false
                    codeLang = ""
                    codeLines.removeAll()
                } else {
                    codeLines.append(line)
                }
                continue
            }

            let trimmed = line.trimmingCharacters(in: .whitespaces)

            if trimmed.hasPrefix("```") {
                flushAllPending()
                inCodeFence = true
                codeLang = String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespaces)
                continue
            }

            // Table line detection
            if trimmed.hasPrefix("|") && trimmed.dropFirst().contains("|") {
                flushProse()
                flushQuote()
                tableBuffer.append(trimmed)
                continue
            } else if !tableBuffer.isEmpty {
                flushTable()
            }

            // Top-level title & subtitle
            if trimmed.hasPrefix("# ") && title == baseName {
                flushAllPending()
                title = String(trimmed.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                continue
            }

            if trimmed.hasPrefix("> ") && subtitle.isEmpty && blocks.isEmpty && proseBuffer.isEmpty && quoteBuffer.isEmpty {
                subtitle = String(trimmed.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                continue
            }

            // Blockquote / Callout
            if trimmed.hasPrefix(">") {
                flushProse()
                let content = String(trimmed.dropFirst()).trimmingCharacters(in: .whitespaces)
                quoteBuffer.append(content)
                continue
            } else if !quoteBuffer.isEmpty {
                flushQuote()
            }

            if trimmed == "---" || trimmed == "***" {
                flushAllPending()
                blocks.append(.divider(id: UUID()))
                continue
            }

            // Headings H2, H3, H4
            if trimmed.hasPrefix("#### ") {
                flushAllPending()
                let h = String(trimmed.dropFirst(5)).trimmingCharacters(in: .whitespaces)
                blocks.append(.heading(id: UUID(), level: 4, text: h))
                continue
            }
            if trimmed.hasPrefix("### ") {
                flushAllPending()
                let id = UUID()
                let h = String(trimmed.dropFirst(4)).trimmingCharacters(in: .whitespaces)
                blocks.append(.heading(id: id, level: 3, text: h))
                sections.append(BookSectionAnchor(id: id, level: 3, title: h))
                continue
            }
            if trimmed.hasPrefix("## ") {
                flushAllPending()
                let id = UUID()
                let h = String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespaces)
                blocks.append(.heading(id: id, level: 2, text: h))
                sections.append(BookSectionAnchor(id: id, level: 2, title: h))
                continue
            }

            // List items (- , * , 1. )
            if let listMatch = parseListLine(line) {
                flushProse()
                blocks.append(.listItem(
                    id: UUID(),
                    bullet: listMatch.bullet,
                    indent: listMatch.indent,
                    text: listMatch.text
                ))
                continue
            }

            if trimmed.isEmpty {
                flushAllPending()
            } else {
                proseBuffer.append(trimmed)
            }
        }

        if inCodeFence && !codeLines.isEmpty {
            blocks.append(.code(id: UUID(), language: codeLang, source: codeLines.joined(separator: "\n")))
        }
        flushAllPending()

        return BookChapter(
            id: filename,
            number: number,
            partTitle: partTitle(for: number),
            title: title,
            subtitle: subtitle,
            filename: filename,
            blocks: blocks,
            sections: sections,
            rawSearchText: markdown
        )
    }

    private static func parseListLine(_ rawLine: String) -> (bullet: String, indent: Int, text: String)? {
        let leadingSpaces = rawLine.prefix(while: { $0 == " " }).count
        let indent = leadingSpaces / 2
        let trimmed = rawLine.dropFirst(leadingSpaces)
        if trimmed.hasPrefix("- ") || trimmed.hasPrefix("* ") {
            return ("•", indent, String(trimmed.dropFirst(2)).trimmingCharacters(in: .whitespaces))
        }
        let digits = trimmed.prefix(while: \.isNumber)
        if !digits.isEmpty {
            let afterDigits = trimmed.dropFirst(digits.count)
            if afterDigits.hasPrefix(". ") {
                return ("\(digits).", indent, String(afterDigits.dropFirst(2)).trimmingCharacters(in: .whitespaces))
            }
        }
        return nil
    }
}

// MARK: - Unified Learning Center Sheet (Book + Tutorials + Stack Lab + Challenges)

enum LearningTab: String, CaseIterable {
    case book = "Book"
    case tutorials = "Tutorials"
    case stackLab = "Stack Lab"
    case challenges = "Challenges"
}

struct LearningCenterSheet: View {
    var initialTab: LearningTab = .book
    var initialBookChapterFilename: String? = nil
    var initialBookSearch: String = ""
    var onRunCode: (String) -> Void
    var onOpenInEditor: (String, String) -> Void
    var onClose: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab: LearningTab = .book
    @StateObject private var labModel = StackLabModel()

    @State private var chapters: [BookChapter] = []
    @State private var selectedChapter: BookChapter?
    @State private var bookSearchQuery: String = ""

    @State private var tutorials: [ShmorthTutorial] = []
    @State private var selectedTutorial: ShmorthTutorial?

    @AppStorage("lastBookChapterID") private var lastBookChapterID: String = ""

    var body: some View {
        VStack(spacing: 0) {
            topHeaderBar
            tabPickerBar
            Divider()

            switch selectedTab {
            case .book:
                bookContentView
            case .tutorials:
                tutorialsContentView
            case .stackLab:
                StackLabView(
                    model: labModel,
                    onRunInConsole: { code in
                        onRunCode(code)
                        closeSheet()
                    },
                    onOpenInEditor: { name, code in
                        onOpenInEditor(name, code)
                        closeSheet()
                    }
                )
            case .challenges:
                ChallengesListView { codeToStep in
                    labModel.loadCode(codeToStep)
                    selectedTab = .stackLab
                }
            }
        }
        .onAppear {
            selectedTab = initialTab
            if chapters.isEmpty {
                chapters = BookLoader.loadBundledBook()
            }
            if tutorials.isEmpty {
                tutorials = LiterateTutorialLoader.loadBundledTutorials()
            }
            if !initialBookSearch.isEmpty {
                bookSearchQuery = initialBookSearch
            }
            if let targetFile = initialBookChapterFilename,
               let match = chapters.first(where: { $0.filename == targetFile }) {
                selectedChapter = match
            }
        }
    }

    private var topHeaderBar: some View {
        HStack {
            if selectedTab == .book, selectedChapter != nil {
                Button {
                    selectedChapter = nil
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Chapters")
                    }
                }
            } else if selectedTab == .tutorials, selectedTutorial != nil {
                Button {
                    selectedTutorial = nil
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                        Text("Tutorials")
                    }
                }
            } else {
                Button("Close") {
                    closeSheet()
                }
            }

            Spacer()

            Text(headerTitle)
                .font(.headline)
                .lineLimit(1)

            Spacer()

            if (selectedTab == .book && selectedChapter != nil) || (selectedTab == .tutorials && selectedTutorial != nil) {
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

    private var headerTitle: String {
        switch selectedTab {
        case .book:
            return selectedChapter?.title ?? "The Shmorth Book"
        case .tutorials:
            return selectedTutorial?.title ?? "Quick Tutorials"
        case .stackLab:
            return "Visual Stack Lab"
        case .challenges:
            return "Coding Challenges"
        }
    }

    private var tabPickerBar: some View {
        Picker("Learn Mode", selection: $selectedTab) {
            ForEach(LearningTab.allCases, id: \.self) { tab in
                Text(tab.rawValue).tag(tab)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(Color(uiColor: .secondarySystemBackground))
    }

    // MARK: - Book Views

    @ViewBuilder
    private var bookContentView: some View {
        if let chapter = selectedChapter {
            BookChapterReaderView(
                chapter: chapter,
                allChapters: chapters,
                initialFilterQuery: bookSearchQuery,
                onSelectChapter: { next in
                    lastBookChapterID = next.id
                    selectedChapter = next
                },
                onRunCode: { code in
                    onRunCode(code)
                    closeSheet()
                },
                onStepCode: { code in
                    labModel.loadCode(code)
                    selectedTab = .stackLab
                },
                onEditCode: { code in
                    let base = (chapter.filename as NSString).deletingPathExtension
                    onOpenInEditor("book-\(base).sth", code)
                    closeSheet()
                }
            )
        } else {
            bookTableOfContentsView
        }
    }

    private var filteredChapters: [(part: String, items: [BookChapter])] {
        let q = bookSearchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let matching = chapters.filter { ch in
            guard !q.isEmpty else { return true }
            return ch.title.lowercased().contains(q)
                || ch.subtitle.lowercased().contains(q)
                || ch.rawSearchText.lowercased().contains(q)
        }
        var grouped: [(part: String, items: [BookChapter])] = []
        for ch in matching {
            if let idx = grouped.firstIndex(where: { $0.part == ch.partTitle }) {
                grouped[idx].items.append(ch)
            } else {
                grouped.append((ch.partTitle, [ch]))
            }
        }
        return grouped
    }

    private var bookTableOfContentsView: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search all 14 chapters & 569 words...", text: $bookSearchQuery)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                if !bookSearchQuery.isEmpty {
                    Button {
                        bookSearchQuery = ""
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

            Divider()

            List {
                if bookSearchQuery.isEmpty,
                   !lastBookChapterID.isEmpty,
                   let resume = chapters.first(where: { $0.id == lastBookChapterID }) {
                    Section("Continue Reading") {
                        Button {
                            selectedChapter = resume
                        } label: {
                            HStack {
                                Label(resume.title, systemImage: "bookmark.fill")
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundColor(.accentColor)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }

                ForEach(filteredChapters, id: \.part) { group in
                    Section(group.part) {
                        ForEach(group.items) { chapter in
                            Button {
                                lastBookChapterID = chapter.id
                                selectedChapter = chapter
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack(spacing: 10) {
                                        Text(chapter.number == 0 ? "★" : "\(chapter.number)")
                                            .font(.system(.caption, design: .monospaced).weight(.bold))
                                            .frame(width: 26, height: 26)
                                            .background(Color.accentColor.opacity(0.16))
                                            .foregroundColor(.accentColor)
                                            .clipShape(Circle())

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(chapter.title)
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundColor(.primary)
                                            if !chapter.subtitle.isEmpty {
                                                Text(chapter.subtitle)
                                                    .font(.caption)
                                                    .foregroundColor(.secondary)
                                                    .lineLimit(2)
                                            }
                                        }
                                        Spacer()
                                        Image(systemName: "chevron.right")
                                            .font(.caption.weight(.semibold))
                                            .foregroundColor(.secondary)
                                    }

                                    if let snippet = searchSnippet(in: chapter, query: bookSearchQuery) {
                                        Text(snippet)
                                            .font(.system(.caption2, design: .monospaced))
                                            .foregroundColor(.accentColor)
                                            .lineLimit(2)
                                            .padding(.leading, 36)
                                    }
                                }
                                .padding(.vertical, 3)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
        }
    }

    private func searchSnippet(in chapter: BookChapter, query: String) -> String? {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return nil }
        for line in chapter.rawSearchText.components(separatedBy: .newlines) {
            if line.localizedCaseInsensitiveContains(q) {
                return line.trimmingCharacters(in: .whitespaces)
            }
        }
        return nil
    }

    // MARK: - Tutorials Tab Content

    @ViewBuilder
    private var tutorialsContentView: some View {
        if let tutorial = selectedTutorial {
            TutorialDetailBody(
                tutorial: tutorial,
                onRunCode: { code in
                    onRunCode(code)
                    closeSheet()
                },
                onStepCode: { code in
                    labModel.loadCode(code)
                    selectedTab = .stackLab
                },
                onOpenInEditor: { name, code in
                    onOpenInEditor(name, code)
                    closeSheet()
                }
            )
        } else {
            List(tutorials) { tutorial in
                Button {
                    selectedTutorial = tutorial
                } label: {
                    HStack(spacing: 12) {
                        Text("\(tutorial.number)")
                            .font(.system(.caption, design: .monospaced).weight(.bold))
                            .frame(width: 26, height: 26)
                            .background(Color.accentColor.opacity(0.16))
                            .foregroundColor(.accentColor)
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 3) {
                            Text(tutorial.title)
                                .font(.headline)
                                .foregroundColor(.primary)
                            if !tutorial.subtitle.isEmpty {
                                Text(tutorial.subtitle)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                .buttonStyle(.plain)
            }
            .listStyle(.insetGrouped)
        }
    }

    private func closeSheet() {
        onClose()
        dismiss()
    }
}

// MARK: - Chapter Reader View

private struct BookChapterReaderView: View {
    let chapter: BookChapter
    let allChapters: [BookChapter]
    var initialFilterQuery: String = ""
    var onSelectChapter: (BookChapter) -> Void
    var onRunCode: (String) -> Void
    var onStepCode: (String) -> Void
    var onEditCode: (String) -> Void

    private var chapterIndex: Int? {
        allChapters.firstIndex(where: { $0.id == chapter.id })
    }

    private var previousChapter: BookChapter? {
        guard let idx = chapterIndex, idx > 0 else { return nil }
        return allChapters[idx - 1]
    }

    private var nextChapter: BookChapter? {
        guard let idx = chapterIndex, idx + 1 < allChapters.count else { return nil }
        return allChapters[idx + 1]
    }

    var body: some View {
        ScrollViewReader { proxy in
            VStack(spacing: 0) {
                if !chapter.sections.isEmpty {
                    HStack {
                        Text(chapter.partTitle)
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(.secondary)
                            .lineLimit(1)
                        Spacer()
                        Menu {
                            ForEach(chapter.sections) { sec in
                                Button(sec.level == 3 ? "  ↳ \(sec.title)" : sec.title) {
                                    withAnimation(.easeInOut(duration: 0.2)) {
                                        proxy.scrollTo(sec.id, anchor: .top)
                                    }
                                }
                            }
                        } label: {
                            Label("Sections (\(chapter.sections.count))", systemImage: "list.bullet.indent")
                                .font(.caption.weight(.semibold))
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 6)
                    .background(Color(uiColor: .secondarySystemBackground).opacity(0.6))
                    Divider()
                }

                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 14) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(chapter.title)
                                .font(.title2.weight(.bold))
                            if !chapter.subtitle.isEmpty {
                                Text(chapter.subtitle)
                                    .font(.subheadline.weight(.medium))
                                    .foregroundColor(.accentColor)
                            }
                        }
                        .id("CHAPTER_TOP")

                        ForEach(chapter.blocks) { block in
                            renderBlock(block)
                                .id(block.id)
                        }

                        Divider().padding(.top, 8)
                        chapterFooterNav(proxy: proxy)
                    }
                    .padding(16)
                }
            }
            .onChange(of: chapter.id) { _ in
                proxy.scrollTo("CHAPTER_TOP", anchor: .top)
            }
        }
    }

    @ViewBuilder
    private func renderBlock(_ block: BookBlock) -> some View {
        switch block {
        case .heading(_, let level, let text):
            inlineMarkdownText(text)
                .font(level == 2 ? .title3.weight(.bold) : (level == 3 ? .headline : .subheadline.weight(.semibold)))
                .padding(.top, level == 2 ? 10 : 4)

        case .prose(_, let text):
            inlineMarkdownText(text)
                .font(.body)
                .foregroundColor(.primary)

        case .listItem(_, let bullet, let indent, let text):
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(bullet)
                    .font(.system(.callout, design: .monospaced).weight(.semibold))
                    .foregroundColor(.accentColor)
                inlineMarkdownText(text)
                    .font(.body)
                    .foregroundColor(.primary)
            }
            .padding(.leading, CGFloat(indent) * 16 + 4)

        case .callout(_, let kind, let body):
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: kind.icon)
                    .foregroundColor(kind.color)
                    .font(.callout)
                    .padding(.top, 2)
                VStack(alignment: .leading, spacing: 4) {
                    if kind != .quote {
                        Text(kind.rawValue)
                            .font(.caption2.weight(.bold))
                            .foregroundColor(kind.color)
                    }
                    inlineMarkdownText(body)
                        .font(.callout)
                        .foregroundColor(.primary)
                }
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(kind.color.opacity(0.1))
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(kind.color)
                    .frame(width: 4)
            }
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

        case .table(_, let headers, let rows):
            ScrollView(.horizontal, showsIndicators: true) {
                VStack(alignment: .leading, spacing: 0) {
                    HStack(spacing: 0) {
                        ForEach(headers.indices, id: \.self) { col in
                            inlineMarkdownText(headers[col])
                                .font(.caption.weight(.bold))
                                .frame(minWidth: col == 0 ? 110 : 150, maxWidth: 320, alignment: .leading)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 8)
                        }
                    }
                    .background(Color.accentColor.opacity(0.14))

                    ForEach(rows.indices, id: \.self) { rIdx in
                        Divider()
                        HStack(alignment: .top, spacing: 0) {
                            ForEach(rows[rIdx].indices, id: \.self) { col in
                                inlineMarkdownText(rows[rIdx][col])
                                    .font(.caption)
                                    .frame(minWidth: col == 0 ? 110 : 150, maxWidth: 320, alignment: .leading)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 7)
                            }
                        }
                        .background(rIdx.isMultiple(of: 2) ? Color.clear : Color.secondary.opacity(0.06))
                    }
                }
            }
            .background(Color(uiColor: .secondarySystemBackground))
            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(Color.secondary.opacity(0.2))
            )

        case .code(_, let language, let source):
            BookCodeBlockCard(
                language: language,
                source: source,
                onRun: { onRunCode(source) },
                onStep: { onStepCode(source) },
                onEdit: { onEditCode(source) }
            )

        case .divider:
            Divider().padding(.vertical, 4)
        }
    }

    private func inlineMarkdownText(_ raw: String) -> Text {
        if let attr = try? AttributedString(
            markdown: raw,
            options: AttributedString.MarkdownParsingOptions(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        ) {
            return Text(attr)
        }
        return Text(raw)
    }

    private func chapterFooterNav(proxy: ScrollViewProxy) -> some View {
        HStack(spacing: 12) {
            if let prev = previousChapter {
                Button {
                    onSelectChapter(prev)
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "arrow.left")
                        Text(prev.number == 0 ? "Preface" : "Ch. \(prev.number)")
                    }
                    .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
            }

            Spacer()

            if let next = nextChapter {
                Button {
                    onSelectChapter(next)
                } label: {
                    HStack(spacing: 4) {
                        Text("Ch. \(next.number): \(next.title)")
                            .lineLimit(1)
                        Image(systemName: "arrow.right")
                    }
                    .font(.caption.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(.vertical, 6)
    }
}

struct BookCodeBlockCard: View {
    let language: String
    let source: String
    var onRun: () -> Void
    var onStep: () -> Void
    var onEdit: () -> Void

    @State private var copied = false

    private var isShmorth: Bool {
        let lower = language.lowercased()
        return lower.isEmpty || lower == "forth" || lower == "shmorth"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 6) {
                Text(language.isEmpty ? "shmorth" : language)
                    .font(.system(.caption2, design: .monospaced).weight(.semibold))
                    .foregroundColor(.secondary)

                Spacer()

                if isShmorth {
                    Button(action: onRun) {
                        Label("Run", systemImage: "play.fill")
                            .font(.caption2.weight(.semibold))
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.mini)

                    Button(action: onStep) {
                        Label("Step", systemImage: "forward.frame")
                            .font(.caption2.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)

                    Button(action: onEdit) {
                        Label("Edit", systemImage: "square.and.pencil")
                            .font(.caption2.weight(.medium))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                }

                Button {
                    UIPasteboard.general.string = source
                    copied = true
                } label: {
                    Image(systemName: copied ? "checkmark" : "doc.on.doc")
                        .font(.caption2)
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
                .accessibilityLabel("Copy Code")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.secondary.opacity(0.1))

            ScrollView(.horizontal, showsIndicators: false) {
                Text(source)
                    .font(.system(.callout, design: .monospaced))
                    .textSelection(.enabled)
                    .padding(10)
            }
        }
        .background(Color(uiColor: .secondarySystemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
    }
}
