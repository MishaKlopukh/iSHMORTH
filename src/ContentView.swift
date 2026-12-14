import SwiftUI

enum WorkspaceMode: String, CaseIterable {
    case console = "Console"
    case editor = "Editor"
}

struct ContentView: View {
    @StateObject private var session = ShmorthSession()
    @StateObject private var workspace = WorkspaceStore()
    @State private var mode: WorkspaceMode = .console
    @State private var inputText = ""
    @State private var showDocs = false
    @State private var docsInitialQuery = ""
    @State private var showTutorials = false
    @FocusState private var isInputFocused: Bool

    private let quickTokens = [
        ".", ".S", "DUP", "DROP", "SWAP", "OVER", "+", "-", "*", "/", ":", ";", "WORDS"
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                stackBar
                Divider()
                switch mode {
                case .console:
                    transcriptView
                    Divider()
                    quickKeyBar
                    inputBar
                case .editor:
                    EditorWorkspaceView(session: session, workspace: workspace) { token in
                        docsInitialQuery = token
                        showDocs = true
                    }
                }
            }
            .navigationTitle("iSHMORTH")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Picker("Workspace Mode", selection: $mode) {
                        ForEach(WorkspaceMode.allCases, id: \.self) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 200)
                }
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button {
                        session.uiStore.isPresented = true
                    } label: {
                        Label("Canvas", systemImage: "rectangle.on.rectangle")
                    }

                    Button {
                        showTutorials = true
                    } label: {
                        Label("Tutorials", systemImage: "graduationcap")
                    }

                    Button {
                        docsInitialQuery = ""
                        showDocs = true
                    } label: {
                        Label("Dictionary", systemImage: "book")
                    }

                    Menu {
                        Picker("Number Base", selection: Binding(
                            get: { session.base },
                            set: { session.setBase($0) }
                        )) {
                            Text("Decimal (10)").tag(Int64(10))
                            Text("Hexadecimal (16)").tag(Int64(16))
                        }

                        Toggle(isOn: Binding(
                            get: { session.trace },
                            set: { _ in session.toggleTrace() }
                        )) {
                            Label("Trace Execution", systemImage: "list.bullet.rectangle")
                        }

                        Divider()

                        Button {
                            session.clearStack()
                        } label: {
                            Label("Clear Stack", systemImage: "square.stack.3d.down.right")
                        }

                        Button {
                            session.clearTranscript()
                        } label: {
                            Label("Clear Console", systemImage: "trash")
                        }

                        Button(role: .destructive) {
                            session.resetVM()
                        } label: {
                            Label("Reset VM", systemImage: "arrow.counterclockwise")
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .sheet(isPresented: $showDocs) {
                DocsSheet(
                    session: session,
                    initialSearchText: docsInitialQuery,
                    onInsertWord: { word in
                        if mode == .editor, let file = workspace.activeFile {
                            let sep = file.content.isEmpty || file.content.hasSuffix(" ") || file.content.hasSuffix("\n") ? "" : " "
                            workspace.updateContent(file.content + sep + word + " ", for: file.id)
                        } else {
                            appendToken(word)
                        }
                    },
                    onClose: {
                        showDocs = false
                    }
                )
            }
            .sheet(isPresented: $showTutorials) {
                TutorialsSheet(
                    onRunCode: { code in
                        mode = .console
                        session.evaluate(code)
                    },
                    onOpenInEditor: { filename, code in
                        workspace.createFile(named: filename, initialContent: code)
                        mode = .editor
                    },
                    onClose: {
                        showTutorials = false
                    }
                )
            }
            .modifier(CanvasSheetModifier(store: session.uiStore) { code in
                session.evaluate(code)
            })
            .onAppear {
                if mode == .console {
                    isInputFocused = true
                }
            }
            .onOpenURL { url in
                if (try? workspace.importFile(from: url)) != nil {
                    mode = .editor
                }
            }
        }
    }

    private var stackBar: some View {
        HStack(spacing: 8) {
            Text("<\(session.stack.count)>")
                .font(.system(.caption, design: .monospaced).weight(.semibold))
                .foregroundColor(.secondary)
                .padding(.leading, 12)

            if session.stack.isEmpty {
                Text("stack empty")
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(.secondary.opacity(0.7))
                    .padding(.vertical, 8)
                Spacer()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(Array(session.stack.enumerated()), id: \.offset) { index, value in
                            Text(session.formatCell(value))
                                .font(.system(.caption, design: .monospaced).weight(index == session.stack.count - 1 ? .semibold : .regular))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    index == session.stack.count - 1
                                        ? Color.accentColor.opacity(0.18)
                                        : Color.secondary.opacity(0.12)
                                )
                                .foregroundColor(index == session.stack.count - 1 ? .accentColor : .primary)
                                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                        }
                    }
                    .padding(.vertical, 6)
                    .padding(.trailing, 12)
                }
            }
        }
        .background(Color(uiColor: .secondarySystemBackground))
    }

    private var transcriptView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 6) {
                    ForEach(session.entries) { entry in
                        TranscriptRow(entry: entry) { text in
                            inputText = text
                            isInputFocused = true
                        }
                        .id(entry.id)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
            }
            .background(Color(uiColor: .systemBackground))
            .onChange(of: session.entries.count) { _ in
                if let lastID = session.entries.last?.id {
                    withAnimation(.easeOut(duration: 0.15)) {
                        proxy.scrollTo(lastID, anchor: .bottom)
                    }
                }
            }
        }
    }

    private var quickKeyBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                ForEach(quickTokens, id: \.self) { token in
                    Button {
                        appendToken(token)
                    } label: {
                        Text(token)
                            .font(.system(.caption, design: .monospaced).weight(.medium))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.secondary.opacity(0.12))
                            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 6)
        }
        .background(Color(uiColor: .secondarySystemBackground))
    }

    private var inputBar: some View {
        HStack(spacing: 8) {
            Text(session.isCompiling ? "..." : "ok>")
                .font(.system(.body, design: .monospaced).weight(.semibold))
                .foregroundColor(session.isCompiling ? .orange : .accentColor)

            CodeTextField(
                placeholder: "Enter shmorth code",
                text: $inputText,
                isFocused: $isInputFocused,
                onSubmit: submitInput
            )
            .frame(height: 28)

            if !session.history.isEmpty {
                Menu {
                    ForEach(session.history.reversed().prefix(15), id: \.self) { item in
                        Button(item) {
                            inputText = item
                            isInputFocused = true
                        }
                    }
                } label: {
                    Image(systemName: "clock.arrow.circlepath")
                        .foregroundColor(.secondary)
                }
            }

            Button(action: submitInput) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.title2)
            }
            .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color(uiColor: .secondarySystemBackground))
    }

    private func appendToken(_ token: String) {
        if inputText.isEmpty || inputText.hasSuffix(" ") {
            inputText += token + " "
        } else {
            inputText += " " + token + " "
        }
        isInputFocused = true
    }

    private func submitInput() {
        let code = inputText
        inputText = ""
        session.evaluate(code)
        isInputFocused = true
    }
}

private struct TranscriptRow: View {
    let entry: TranscriptEntry
    let onReuse: (String) -> Void

    var body: some View {
        Group {
            switch entry.kind {
            case .input(let compiling):
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(compiling ? "..." : "ok>")
                        .foregroundColor(compiling ? .orange : .accentColor)
                        .fontWeight(.semibold)
                    Text(entry.text)
                        .foregroundColor(.primary)
                }
                .onTapGesture {
                    onReuse(entry.text)
                }
            case .output:
                Text(entry.text)
                    .foregroundColor(.primary)
                    .textSelection(.enabled)
            case .error:
                Text(entry.text)
                    .foregroundColor(.red)
                    .textSelection(.enabled)
            case .system:
                Text(entry.text)
                    .foregroundColor(.secondary)
                    .italic()
            }
        }
        .font(.system(.callout, design: .monospaced))
        .frame(maxWidth: .infinity, alignment: .leading)
        .contextMenu {
            Button {
                UIPasteboard.general.string = entry.text
            } label: {
                Label("Copy", systemImage: "doc.on.doc")
            }
            if case .input = entry.kind {
                Button {
                    onReuse(entry.text)
                } label: {
                    Label("Load into Input", systemImage: "arrow.uturn.left")
                }
            }
        }
    }
}

private struct CanvasSheetModifier: ViewModifier {
    @ObservedObject var store: ShmorthUIStore
    var onAction: (String) -> Void

    func body(content: Content) -> some View {
        content.sheet(isPresented: $store.isPresented) {
            ShmorthCanvasSheet(store: store, onAction: onAction)
        }
    }
}
