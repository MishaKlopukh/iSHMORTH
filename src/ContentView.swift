import SwiftUI

enum ConsoleDetent: String {
    case collapsed
    case half
    case full
}

struct ContentView: View {
    @StateObject private var session = ShmorthSession()
    @StateObject private var workspace = WorkspaceStore()
    @ObservedObject private var launchRouter = ShmorthLaunchRouter.shared
    @AppStorage("consoleExpandedDetent") private var preferredExpandedRaw: String = ConsoleDetent
        .full.rawValue
    @State private var consoleDetent: ConsoleDetent = .collapsed

    private var preferredExpandedDetent: ConsoleDetent {
        ConsoleDetent(rawValue: preferredExpandedRaw) == .half ? .half : .full
    }
    @State private var inputText = ""
    @State private var showDocs = false
    @State private var showInspector = false
    @State private var docsInitialQuery = ""
    @State private var showTutorials = false
    @State private var learningInitialTab: LearningTab = .book
    @State private var learningInitialChapter: String? = nil
    @State private var learningInitialSearch: String = ""
    @FocusState private var isInputFocused: Bool
    @Environment(\.openWindow) private var openWindow

    private let quickTokens = [
        ".", ".S", "DUP", "DROP", "SWAP", "OVER", "+", "-", "*", "/", ":", ";", "WORDS",
    ]

    var body: some View {
        Group {
            if launchRouter.isStandaloneActive {
                ShmorthCanvasSheet(
                    store: session.uiStore,
                    isStandalone: true,
                    onExitStandalone: {
                        launchRouter.isStandaloneActive = false
                    },
                    onAction: { code in
                        session.evaluate(code)
                    }
                )
            } else {
                NavigationStack {
                    GeometryReader { geo in
                        VStack(spacing: 0) {
                            if consoleDetent != .full {
                                EditorWorkspaceView(session: session, workspace: workspace) {
                                    token in
                                    docsInitialQuery = token
                                    showDocs = true
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                            }

                            consoleDrawer(totalHeight: geo.size.height)
                        }
                    }
                    .navigationTitle("iSHMORTH")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItemGroup(placement: .navigationBarTrailing) {
                            Button {
                                session.uiStore.isPresented = true
                            } label: {
                                Label("Canvas", systemImage: "rectangle.on.rectangle")
                            }

                            Button {
                                learningInitialTab = .book
                                learningInitialChapter = nil
                                learningInitialSearch = ""
                                showTutorials = true
                            } label: {
                                Label("Learn", systemImage: "graduationcap")
                            }

                            Button {
                                docsInitialQuery = ""
                                showDocs = true
                            } label: {
                                Label("Dictionary", systemImage: "book")
                            }

                            Menu {
                                Picker(
                                    "Number Base",
                                    selection: Binding(
                                        get: { session.base },
                                        set: { session.setBase($0) }
                                    )
                                ) {
                                    Text("Decimal (10)").tag(Int64(10))
                                    Text("Hexadecimal (16)").tag(Int64(16))
                                }

                                Toggle(
                                    isOn: Binding(
                                        get: { session.trace },
                                        set: { _ in session.toggleTrace() }
                                    )
                                ) {
                                    Label("Trace Execution", systemImage: "list.bullet.rectangle")
                                }

                                Divider()

                                Button {
                                    learningInitialTab = .stackLab
                                    learningInitialChapter = nil
                                    learningInitialSearch = ""
                                    showTutorials = true
                                } label: {
                                    Label(
                                        "Visual Stack Lab", systemImage: "sparkles.rectangle.stack")
                                }

                                Button {
                                    learningInitialTab = .challenges
                                    learningInitialChapter = nil
                                    learningInitialSearch = ""
                                    showTutorials = true
                                } label: {
                                    Label("Coding Challenges", systemImage: "checkmark.seal")
                                }

                                Button {
                                    showInspector = true
                                } label: {
                                    Label("Inspector", systemImage: "ladybug")
                                }

                                Button {
                                    session.drawStore.isPresented = true
                                } label: {
                                    Label("2D Drawing", systemImage: "scribble.variable")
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
                    .modifier(DrawCanvasSheetModifier(store: session.drawStore))
                    .modifier(MapSheetModifier(store: session.mapStore))
                    .modifier(ChartSheetModifier(store: session.chartStore))
                    .modifier(WebSheetModifier(store: session.webStore))
                    .modifier(CameraScannerSheetModifier(store: session.cameraStore))
                    .sheet(isPresented: $showInspector) {
                        ShmorthInspectorSheet(session: session)
                    }
                    .sheet(isPresented: $showDocs) {
                        DocsSheet(
                            session: session,
                            initialSearchText: docsInitialQuery,
                            onInsertWord: { word in
                                if consoleDetent != .full, let file = workspace.activeFile {
                                    let sep =
                                        file.content.isEmpty || file.content.hasSuffix(" ")
                                            || file.content.hasSuffix("\n") ? "" : " "
                                    workspace.updateContent(
                                        file.content + sep + word + " ", for: file.id)
                                } else {
                                    appendToken(word)
                                }
                            },
                            onOpenInBook: { vocabName, wordName in
                                learningInitialTab = .book
                                learningInitialChapter = BookLoader.chapterFilename(
                                    forVocabulary: vocabName)
                                learningInitialSearch = wordName
                                showTutorials = true
                            },
                            onClose: {
                                showDocs = false
                            }
                        )
                    }
                    .sheet(isPresented: $showTutorials) {
                        LearningCenterSheet(
                            initialTab: learningInitialTab,
                            initialBookChapterFilename: learningInitialChapter,
                            initialBookSearch: learningInitialSearch,
                            onRunCode: { code in
                                withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                                    if consoleDetent == .collapsed {
                                        consoleDetent = preferredExpandedDetent
                                    }
                                }
                                session.evaluate(code)
                            },
                            onOpenInEditor: { filename, code in
                                workspace.createFile(named: filename, initialContent: code)
                                if consoleDetent == .full {
                                    withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                                        consoleDetent = .half
                                    }
                                }
                            },
                            onClose: {
                                showTutorials = false
                            }
                        )
                    }
                    .modifier(
                        CanvasSheetModifier(store: session.uiStore) { code in
                            session.evaluate(code)
                        }
                    )
                    .onAppear {
                        if consoleDetent != .collapsed {
                            isInputFocused = true
                        }
                    }
                    .onOpenURL { url in
                        if (try? workspace.importFile(from: url)) != nil {
                            if consoleDetent == .full {
                                consoleDetent = .half
                            }
                        }
                    }
                }
            }
        }
        .onAppear {
            handlePendingStandaloneLaunch()
        }
        .onChange(of: launchRouter.pendingFilename) { _ in
            handlePendingStandaloneLaunch()
        }
    }

    private func handlePendingStandaloneLaunch() {
        guard let filename = launchRouter.pendingFilename else { return }
        launchRouter.pendingFilename = nil
        if UIApplication.shared.supportsMultipleScenes {
            openWindow(id: "standalone-app", value: filename)
            return
        }
        let fileURL = WorkspaceStore.defaultWorkspaceURL.appendingPathComponent(filename)
        guard let source = try? String(contentsOf: fileURL, encoding: .utf8) else { return }
        session.resetVM()
        session.evaluate(source)
        session.uiStore.isPresented = false
        launchRouter.isStandaloneActive = true
    }

    @ViewBuilder
    private func consoleDrawer(totalHeight: CGFloat) -> some View {
        VStack(spacing: 0) {
            Divider()
            HStack(spacing: 8) {
                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                        consoleDetent =
                            (consoleDetent == .collapsed) ? preferredExpandedDetent : .collapsed
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "terminal")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.accentColor)
                        Text("Console")
                            .font(.system(.caption, design: .monospaced).weight(.semibold))
                            .foregroundColor(.primary)
                        Text("<\(session.stack.count)>")
                            .font(.system(.caption2, design: .monospaced))
                            .foregroundColor(.secondary)
                        if consoleDetent == .collapsed, let status = session.lastRunStatus {
                            Text(status.text)
                                .font(.system(.caption2, design: .monospaced))
                                .foregroundColor(status.isError ? .red : .secondary)
                                .lineLimit(1)
                                .truncationMode(.tail)
                        }
                        Spacer(minLength: 4)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)

                if consoleDetent != .collapsed {
                    Button {
                        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                            let next: ConsoleDetent = (consoleDetent == .full) ? .half : .full
                            consoleDetent = next
                            preferredExpandedRaw = next.rawValue
                        }
                    } label: {
                        Image(
                            systemName: consoleDetent == .full
                                ? "arrow.down.right.and.arrow.up.left"
                                : "arrow.up.left.and.arrow.down.right"
                        )
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                        .padding(4)
                    }
                    .buttonStyle(.plain)
                }

                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
                        consoleDetent =
                            (consoleDetent == .collapsed) ? preferredExpandedDetent : .collapsed
                    }
                } label: {
                    Image(systemName: consoleDetent == .collapsed ? "chevron.up" : "chevron.down")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                        .padding(4)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color(uiColor: .secondarySystemBackground))

            if consoleDetent != .collapsed {
                Divider()
                stackBar
                Divider()
                transcriptView
                Divider()
                quickKeyBar
                inputBar
            }
        }
        .frame(
            height: consoleDetent == .collapsed
                ? nil
                : (consoleDetent == .full ? totalHeight : max(240, totalHeight * 0.45))
        )
        .background(Color(uiColor: .systemBackground))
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
                                .font(
                                    .system(.caption, design: .monospaced).weight(
                                        index == session.stack.count - 1 ? .semibold : .regular)
                                )
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    index == session.stack.count - 1
                                        ? Color.accentColor.opacity(0.18)
                                        : Color.secondary.opacity(0.12)
                                )
                                .foregroundColor(
                                    index == session.stack.count - 1 ? .accentColor : .primary
                                )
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

private struct DrawCanvasSheetModifier: ViewModifier {
    @ObservedObject var store: ShmorthDrawStore

    func body(content: Content) -> some View {
        content.sheet(isPresented: $store.isPresented) {
            ShmorthDrawCanvasSheet(store: store)
        }
    }
}

private struct MapSheetModifier: ViewModifier {
    @ObservedObject var store: ShmorthMapStore

    func body(content: Content) -> some View {
        content.sheet(isPresented: $store.isPresented) {
            ShmorthMapSheet(store: store)
        }
    }
}

private struct ChartSheetModifier: ViewModifier {
    @ObservedObject var store: ShmorthChartStore

    func body(content: Content) -> some View {
        content.sheet(isPresented: $store.isPresented) {
            ShmorthChartSheet(store: store)
        }
    }
}

private struct WebSheetModifier: ViewModifier {
    @ObservedObject var store: ShmorthWebStore

    func body(content: Content) -> some View {
        content.sheet(isPresented: $store.isPresented) {
            ShmorthWebSheet(store: store)
        }
    }
}

private struct CameraScannerSheetModifier: ViewModifier {
    @ObservedObject var store: ShmorthCameraStore

    func body(content: Content) -> some View {
        content.sheet(isPresented: $store.isPresented) {
            ShmorthCameraScannerSheet(store: store)
        }
    }
}
