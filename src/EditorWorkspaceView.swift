import SwiftUI
import UniformTypeIdentifiers

struct EditorWorkspaceView: View {
    @ObservedObject var session: ShmorthSession
    @ObservedObject var workspace: WorkspaceStore
    var onLookupDoc: (String) -> Void = { _ in }

    @State private var cursorInfo = EditorCursorInfo()
    @State private var pendingInsertion: CompletionInsertion?

    @State private var showNewFileAlert = false
    @State private var newFileName = ""
    @State private var showFileImporter = false
    @State private var importErrorMessage: String?
    @State private var renamingFile: WorkspaceFile?
    @State private var renameText = ""
    @Environment(\.openWindow) private var openWindow

    private var activeFile: WorkspaceFile? {
        workspace.activeFile
    }

    private var completions: [DocWord] {
        let prefix = cursorInfo.tokenPrefix.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !prefix.isEmpty else { return [] }
        let upper = prefix.uppercased()

        var seen: Set<String> = []
        var startsWith: [DocWord] = []
        var contains: [DocWord] = []

        for word in session.completionWords {
            let key = word.name.uppercased()
            guard key != upper, !seen.contains(key) else { continue }
            if key.hasPrefix(upper) {
                seen.insert(key)
                startsWith.append(word)
            } else if key.contains(upper) {
                seen.insert(key)
                contains.append(word)
            }
        }

        return Array((startsWith + contains).prefix(12))
    }

    var body: some View {
        VStack(spacing: 0) {
            fileTabBar
            Divider()
            editorToolbar
            Divider()

            if let file = activeFile {
                ShmorthCodeEditor(
                    text: Binding(
                        get: { file.content },
                        set: { workspace.updateContent($0, for: file.id) }
                    ),
                    knownWords: session.knownWords,
                    cursorInfo: $cursorInfo,
                    pendingInsertion: $pendingInsertion,
                    onLookupDoc: onLookupDoc
                )
                .background(Color(uiColor: .systemBackground))
            } else {
                Spacer()
                Text("No file selected")
                    .foregroundColor(.secondary)
                Spacer()
            }

            if !completions.isEmpty {
                Divider()
                autocompleteBar
            }

            if let status = session.lastRunStatus {
                Divider()
                runStatusBar(status)
            }
        }
        .alert("New File", isPresented: $showNewFileAlert) {
            TextField("filename.sth", text: $newFileName)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            Button("Create") {
                workspace.createFile(named: newFileName)
                newFileName = ""
            }
            Button("Cancel", role: .cancel) {
                newFileName = ""
            }
        } message: {
            Text("Enter a name for the new .sth file.")
        }
        .alert("Rename File", isPresented: Binding(
            get: { renamingFile != nil },
            set: { if !$0 { renamingFile = nil } }
        )) {
            TextField("filename.sth", text: $renameText)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            Button("Rename") {
                if let file = renamingFile {
                    workspace.renameFile(id: file.id, to: renameText)
                }
                renamingFile = nil
                renameText = ""
            }
            Button("Cancel", role: .cancel) {
                renamingFile = nil
                renameText = ""
            }
        }
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.plainText, .text, .data],
            allowsMultipleSelection: true
        ) { result in
            switch result {
            case .success(let urls):
                for url in urls {
                    do {
                        try workspace.importFile(from: url)
                    } catch {
                        importErrorMessage = "Could not open \(url.lastPathComponent): \(error.localizedDescription)"
                    }
                }
            case .failure(let error):
                importErrorMessage = error.localizedDescription
            }
        }
        .alert("Open File Failed", isPresented: Binding(
            get: { importErrorMessage != nil },
            set: { if !$0 { importErrorMessage = nil } }
        )) {
            Button("OK", role: .cancel) {
                importErrorMessage = nil
            }
        } message: {
            Text(importErrorMessage ?? "")
        }
    }

    private var fileTabBar: some View {
        HStack(spacing: 0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(workspace.files) { file in
                        let isActive = file.id == activeFile?.id
                        Button {
                            workspace.activeFileID = file.id
                        } label: {
                            HStack(spacing: 5) {
                                Image(systemName: "doc.text")
                                    .font(.caption2)
                                Text(file.name)
                                    .font(.system(.caption, design: .monospaced).weight(isActive ? .semibold : .regular))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(isActive ? Color.accentColor.opacity(0.18) : Color.secondary.opacity(0.1))
                            .foregroundColor(isActive ? .accentColor : .primary)
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            Button {
                    try? file.content.write(to: file.url, atomically: true, encoding: .utf8)
                    if UIApplication.shared.supportsMultipleScenes {
                        openWindow(id: "standalone-app", value: file.name)
                    } else {
                        ShmorthLaunchRouter.shared.launchStandalone(filename: file.name)
                    }
                } label: {
                    Image(systemName: "macwindow.badge.plus")
                        .font(.caption.weight(.medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .accessibilityLabel("Launch in App Window")

                ShareLink(item: file.url) {
                                Label("Share", systemImage: "square.and.arrow.up")
                            }
                            Button {
                                renameText = file.name
                                renamingFile = file
                            } label: {
                                Label("Rename", systemImage: "pencil")
                            }
                            Button {
                                workspace.duplicateFile(id: file.id)
                            } label: {
                                Label("Duplicate", systemImage: "plus.square.on.square")
                            }
                            if workspace.files.count > 1 {
                                Divider()
                                Button(role: .destructive) {
                                    workspace.deleteFile(id: file.id)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
            }

            Divider()
                .frame(height: 20)

            Button {
                showFileImporter = true
            } label: {
                Image(systemName: "folder")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
            }
            .accessibilityLabel("Open File")

            Button {
                newFileName = ""
                showNewFileAlert = true
            } label: {
                Image(systemName: "plus")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
            }
            .accessibilityLabel("New File")
        }
        .background(Color(uiColor: .secondarySystemBackground))
    }

    private var editorToolbar: some View {
        HStack(spacing: 12) {
            if let file = activeFile {
                Button {
                    session.runFile(file, resetBeforeRun: false)
                } label: {
                    Label("Run", systemImage: "play.fill")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)

                Button {
                    session.runFile(file, resetBeforeRun: true)
                } label: {
                    Label("Reset & Run", systemImage: "arrow.counterclockwise")
                        .font(.caption.weight(.medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)

                Button {
                    try? file.content.write(to: file.url, atomically: true, encoding: .utf8)
                    if UIApplication.shared.supportsMultipleScenes {
                        openWindow(id: "standalone-app", value: file.name)
                    } else {
                        ShmorthLaunchRouter.shared.launchStandalone(filename: file.name)
                    }
                } label: {
                    Image(systemName: "macwindow.badge.plus")
                        .font(.caption.weight(.medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .accessibilityLabel("Launch in App Window")

                ShareLink(item: file.url) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.caption.weight(.medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
                .accessibilityLabel("Share File")
            }

            Spacer()

            Text("Ln \(cursorInfo.line), Col \(cursorInfo.column)")
                .font(.system(.caption2, design: .monospaced))
                .foregroundColor(.secondary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color(uiColor: .secondarySystemBackground))
    }

    private var autocompleteBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(completions) { word in
                    Button {
                        pendingInsertion = CompletionInsertion(
                            word: word.name,
                            range: cursorInfo.tokenRange
                        )
                    } label: {
                        HStack(spacing: 4) {
                            Text(word.name)
                                .font(.system(.caption, design: .monospaced).weight(.semibold))
                                .foregroundColor(.primary)
                            if let effect = word.stackEffect {
                                Text(effect)
                                    .font(.system(.caption2, design: .monospaced))
                                    .foregroundColor(.accentColor)
                            }
                            Text(word.vocab)
                                .font(.system(size: 9, weight: .medium, design: .monospaced))
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(Color.secondary.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
        }
        .background(Color(uiColor: .secondarySystemBackground))
    }

    private func runStatusBar(_ status: (text: String, isError: Bool)) -> some View {
        HStack(spacing: 8) {
            Image(systemName: status.isError ? "exclamationmark.triangle.fill" : "terminal")
                .font(.caption)
                .foregroundColor(status.isError ? .red : .green)
            Text(status.text.replacingOccurrences(of: "\n", with: " "))
                .font(.system(.caption, design: .monospaced))
                .foregroundColor(status.isError ? .red : .primary)
                .lineLimit(2)
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(status.isError ? Color.red.opacity(0.1) : Color(uiColor: .secondarySystemBackground))
    }
}
