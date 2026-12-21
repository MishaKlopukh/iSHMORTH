import SwiftUI

enum LiterateBlock: Identifiable {
    case heading(id: UUID, text: String)
    case prose(id: UUID, text: String)
    case code(id: UUID, language: String, source: String)

    var id: UUID {
        switch self {
        case .heading(let id, _),
             .prose(let id, _),
             .code(let id, _, _):
            return id
        }
    }
}

struct ShmorthTutorial: Identifiable {
    let id: String
    let number: Int
    let title: String
    let subtitle: String
    let filename: String
    let blocks: [LiterateBlock]

    var combinedCode: String {
        blocks.compactMap { block -> String? in
            guard case .code(_, let lang, let source) = block else { return nil }
            let lower = lang.lowercased()
            guard lower.isEmpty || lower == "forth" || lower == "shmorth" else { return nil }
            return source
        }
        .joined(separator: "\n\n")
    }
}

enum LiterateTutorialLoader {
    static func loadBundledTutorials() -> [ShmorthTutorial] {
        let urls = Bundle.main.urls(forResourcesWithExtension: "md", subdirectory: "Tutorials")
            ?? Bundle.main.urls(forResourcesWithExtension: "md", subdirectory: nil)
            ?? []

        return urls
            .sorted { $0.lastPathComponent.localizedStandardCompare($1.lastPathComponent) == .orderedAscending }
            .enumerated()
            .compactMap { index, url in
                guard let raw = try? String(contentsOf: url, encoding: .utf8) else { return nil }
                return parse(markdown: raw, filename: url.lastPathComponent, fallbackNumber: index + 1)
            }
    }

    static func parse(markdown: String, filename: String, fallbackNumber: Int) -> ShmorthTutorial {
        let lines = markdown.components(separatedBy: .newlines)
        let baseName = (filename as NSString).deletingPathExtension
        let parsedNumber = baseName
            .split(separator: "-")
            .first
            .flatMap { Int($0) } ?? fallbackNumber

        var title = baseName
        var subtitle = ""
        var blocks: [LiterateBlock] = []
        var proseBuffer: [String] = []

        var inCodeFence = false
        var codeLang = ""
        var codeLines: [String] = []

        func flushProse() {
            let joined = proseBuffer
                .joined(separator: "\n")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !joined.isEmpty {
                blocks.append(.prose(id: UUID(), text: joined))
            }
            proseBuffer.removeAll()
        }

        for line in lines {
            if inCodeFence {
                if line.trimmingCharacters(in: .whitespaces).hasPrefix("```") {
                    let source = codeLines.joined(separator: "\n")
                        .trimmingCharacters(in: .newlines)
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
                flushProse()
                inCodeFence = true
                codeLang = String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespaces)
                continue
            }

            if trimmed.hasPrefix("# ") && title == baseName {
                title = String(trimmed.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                continue
            }

            if trimmed.hasPrefix("> ") && subtitle.isEmpty && blocks.isEmpty && proseBuffer.isEmpty {
                subtitle = String(trimmed.dropFirst(2)).trimmingCharacters(in: .whitespaces)
                continue
            }

            if trimmed.hasPrefix("## ") {
                flushProse()
                let heading = String(trimmed.dropFirst(3)).trimmingCharacters(in: .whitespaces)
                blocks.append(.heading(id: UUID(), text: heading))
                continue
            }

            if trimmed.isEmpty {
                flushProse()
            } else {
                proseBuffer.append(line)
            }
        }

        if inCodeFence && !codeLines.isEmpty {
            let source = codeLines.joined(separator: "\n")
            blocks.append(.code(id: UUID(), language: codeLang, source: source))
        }
        flushProse()

        let sthFilename = "tut-\(baseName).sth"
        return ShmorthTutorial(
            id: filename,
            number: parsedNumber,
            title: title,
            subtitle: subtitle,
            filename: sthFilename,
            blocks: blocks
        )
    }
}

struct TutorialsSheet: View {
    var onRunCode: (String) -> Void
    var onOpenInEditor: (String, String) -> Void
    var onClose: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var tutorials: [ShmorthTutorial] = []
    @State private var selectedTutorial: ShmorthTutorial?

    var body: some View {
        VStack(spacing: 0) {
            headerBar
            Divider()
            if let tutorial = selectedTutorial {
                detailView(tutorial)
            } else {
                listView
            }
        }
        .onAppear {
            if tutorials.isEmpty {
                tutorials = LiterateTutorialLoader.loadBundledTutorials()
            }
        }
    }

    private var headerBar: some View {
        HStack {
            if selectedTutorial != nil {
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

            Text(selectedTutorial?.title ?? "Tutorials")
                .font(.headline)
                .lineLimit(1)

            Spacer()

            if selectedTutorial != nil {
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

    private var listView: some View {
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

    private func detailView(_ tutorial: ShmorthTutorial) -> some View {
        TutorialDetailBody(
            tutorial: tutorial,
            onRunCode: { code in
                onRunCode(code)
                closeSheet()
            },
            onStepCode: nil,
            onOpenInEditor: { name, code in
                onOpenInEditor(name, code)
                closeSheet()
            }
        )
    }

    private func closeSheet() {
        onClose()
        dismiss()
    }
}

struct TutorialDetailBody: View {
    let tutorial: ShmorthTutorial
    var onRunCode: (String) -> Void
    var onStepCode: ((String) -> Void)? = nil
    var onOpenInEditor: (String, String) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if !tutorial.subtitle.isEmpty {
                    Text(tutorial.subtitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.accentColor)
                }

                ForEach(tutorial.blocks) { block in
                    switch block {
                    case .heading(_, let text):
                        Text(text)
                            .font(.headline)
                            .padding(.top, 4)

                    case .prose(_, let text):
                        if let attributed = try? AttributedString(markdown: text) {
                            Text(attributed)
                                .font(.body)
                                .foregroundColor(.primary)
                        } else {
                            Text(text)
                                .font(.body)
                                .foregroundColor(.primary)
                        }

                    case .code(_, let language, let source):
                        VStack(alignment: .leading, spacing: 0) {
                            HStack {
                                Text(language.isEmpty ? "shmorth" : language)
                                    .font(.system(.caption2, design: .monospaced).weight(.semibold))
                                    .foregroundColor(.secondary)
                                Spacer()
                                Button {
                                    onRunCode(source)
                                } label: {
                                    Label("Run", systemImage: "play.fill")
                                        .font(.caption.weight(.semibold))
                                }
                                .buttonStyle(.borderedProminent)
                                .controlSize(.mini)

                                if let onStepCode {
                                    Button {
                                        onStepCode(source)
                                    } label: {
                                        Label("Step", systemImage: "forward.frame")
                                            .font(.caption.weight(.semibold))
                                    }
                                    .buttonStyle(.bordered)
                                    .controlSize(.mini)
                                }

                                Button {
                                    onOpenInEditor(tutorial.filename, source)
                                } label: {
                                    Label("Edit", systemImage: "square.and.pencil")
                                        .font(.caption.weight(.medium))
                                }
                                .buttonStyle(.bordered)
                                .controlSize(.mini)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.secondary.opacity(0.1))

                            Text(source)
                                .font(.system(.callout, design: .monospaced))
                                .textSelection(.enabled)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(10)
                        }
                        .background(Color(uiColor: .secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    }
                }

                if !tutorial.combinedCode.isEmpty {
                    Divider()
                        .padding(.top, 4)

                    HStack(spacing: 10) {
                        Button {
                            onRunCode(tutorial.combinedCode)
                        } label: {
                            Label("Run All in Console", systemImage: "play.fill")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)

                        Button {
                            onOpenInEditor(tutorial.filename, tutorial.combinedCode)
                        } label: {
                            Label("Open All in Editor", systemImage: "square.and.pencil")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
            .padding(16)
        }
    }
}
