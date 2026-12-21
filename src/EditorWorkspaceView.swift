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
    @State private var targetFolderForNewItem = ""
    @State private var showNewFolderAlert = false
    @State private var newFolderName = ""
    @State private var showExplorer = false
    @State private var didConfigureExplorer = false
    @State private var expandedFolders: Set<String> = []
    @State private var showFileImporter = false
    @State private var importErrorMessage: String?
    @State private var renamingFile: WorkspaceFile?
    @State private var renameText = ""
    @State private var showSearchBar = false
    @State private var showReplaceRow = false
    @State private var searchQuery = ""
    @State private var replaceText = ""
    @State private var matchCase = false
    @State private var activeMatchIndex = 0
    @State private var showTraceback = false
    @State private var pendingJump: EditorJumpRequest?
    @State private var shortcutFileForSheet: WorkspaceFile?
    @Environment(\.openWindow) private var openWindow
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private var isCompactWidth: Bool {
        horizontalSizeClass == .compact
    }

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
        HStack(spacing: 0) {
            if showExplorer && !isCompactWidth {
                fileExplorerSidebar
                    .frame(width: 200)
                Divider()
            }

            VStack(spacing: 0) {
                fileTabBar
                Divider()
                editorToolbar
                if showSearchBar, let file = activeFile {
                    Divider()
                    findReplaceBar(for: file)
                }
                Divider()

                ZStack(alignment: .leading) {
                    VStack(spacing: 0) {
                        if let file = activeFile {
                            let matches = showSearchBar ? findRanges(in: file.content) : []
                            let clampedIdx: Int? = matches.isEmpty ? nil : min(activeMatchIndex, matches.count - 1)
                            ShmorthCodeEditor(
                                text: Binding(
                                    get: { file.content },
                                    set: { workspace.updateContent($0, for: file.id) }
                                ),
                                knownWords: session.knownWords,
                                cursorInfo: $cursorInfo,
                                pendingInsertion: $pendingInsertion,
                                pendingJump: pendingJump,
                                searchMatches: matches,
                                activeSearchIndex: clampedIdx,
                                onLookupDoc: onLookupDoc,
                                onToggleFind: {
                                    withAnimation(.easeInOut(duration: 0.18)) {
                                        showSearchBar.toggle()
                                    }
                                },
                                onRun: {
                                    session.runFile(file, resetBeforeRun: false)
                                },
                                onCloseTab: {
                                    workspace.closeTab(id: file.id)
                                }
                            )
                            .background(Color(uiColor: .systemBackground))
                        } else {
                            Spacer()
                            VStack(spacing: 8) {
                                Image(systemName: "doc.text.magnifyingglass")
                                    .font(.largeTitle)
                                    .foregroundColor(.secondary)
                                Text("No open tabs")
                                    .font(.headline)
                                    .foregroundColor(.secondary)
                                Text("Tap the sidebar icon to browse files or + to create one.")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 16)
                            }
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

                    if showExplorer && isCompactWidth {
                        Color.black.opacity(0.22)
                            .ignoresSafeArea()
                            .onTapGesture {
                                withAnimation(.easeInOut(duration: 0.18)) {
                                    showExplorer = false
                                }
                            }

                        HStack(spacing: 0) {
                            fileExplorerSidebar
                                .frame(width: 210)
                                .background(Color(uiColor: .systemBackground))
                            Divider()
                        }
                        .shadow(color: .black.opacity(0.18), radius: 8, x: 3, y: 0)
                        .transition(.move(edge: .leading))
                    }
                }
            }
        }
        .onAppear {
            if !didConfigureExplorer {
                showExplorer = (horizontalSizeClass == .regular)
                didConfigureExplorer = true
            }
        }
        .onChange(of: horizontalSizeClass) { newSize in
            if newSize == .compact {
                showExplorer = false
            } else if newSize == .regular && !didConfigureExplorer {
                showExplorer = true
                didConfigureExplorer = true
            }
        }
        .sheet(item: $shortcutFileForSheet) { file in
            ShmorthHomeScreenSheet(filename: file.relativePath)
        }
        .alert("New Folder", isPresented: $showNewFolderAlert) {
            TextField("folder-name", text: $newFolderName)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            Button("Create") {
                workspace.createFolder(named: newFolderName, in: targetFolderForNewItem)
                if !targetFolderForNewItem.isEmpty {
                    expandedFolders.insert(targetFolderForNewItem)
                }
                newFolderName = ""
                targetFolderForNewItem = ""
            }
            Button("Cancel", role: .cancel) {
                newFolderName = ""
                targetFolderForNewItem = ""
            }
        } message: {
            Text("Enter a name for the new folder.")
        }
        .alert("New File", isPresented: $showNewFileAlert) {
            TextField("filename.sth", text: $newFileName)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            Button("Create") {
                workspace.createFile(named: newFileName, in: targetFolderForNewItem)
                if !targetFolderForNewItem.isEmpty {
                    expandedFolders.insert(targetFolderForNewItem)
                }
                newFileName = ""
                targetFolderForNewItem = ""
            }
            Button("Cancel", role: .cancel) {
                newFileName = ""
                targetFolderForNewItem = ""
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

    private var fileExplorerSidebar: some View {
        VStack(spacing: 0) {
            HStack(spacing: 6) {
                Text("EXPLORER")
                    .font(.caption2.weight(.bold))
                    .foregroundColor(.secondary)
                Spacer()
                Button {
                    targetFolderForNewItem = ""
                    newFileName = ""
                    showNewFileAlert = true
                } label: {
                    Image(systemName: "doc.badge.plus")
                        .font(.caption)
                }
                .accessibilityLabel("New File")

                Button {
                    targetFolderForNewItem = ""
                    newFolderName = ""
                    showNewFolderAlert = true
                } label: {
                    Image(systemName: "folder.badge.plus")
                        .font(.caption)
                }
                .accessibilityLabel("New Folder")

                Button {
                    workspace.loadFromDisk()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .font(.caption)
                }
                .accessibilityLabel("Refresh Workspace")
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(Color(uiColor: .secondarySystemBackground))

            Divider()

            ScrollView {
                LazyVStack(alignment: .leading, spacing: 2) {
                    explorerRows(in: "", depth: 0)
                }
                .padding(.vertical, 6)
                .padding(.horizontal, 6)
            }
        }
        .background(Color(uiColor: .secondarySystemBackground).opacity(0.5))
    }

    private func childFolders(in parent: String) -> [String] {
        workspace.folders.filter { folder in
            let dir = (folder as NSString).deletingLastPathComponent
            let norm = dir == "." ? "" : dir
            return norm == parent
        }
    }

    private func explorerRows(in folder: String, depth: Int) -> AnyView {
        let subFolders = childFolders(in: folder)
        let folderFiles = workspace.files.filter { $0.folderPath == folder }
        return AnyView(
            Group {
                ForEach(subFolders, id: \.self) { sub in
                    let isExpanded = expandedFolders.contains(sub)
                    let displayName = (sub as NSString).lastPathComponent
                    Button {
                        if isExpanded {
                            expandedFolders.remove(sub)
                        } else {
                            expandedFolders.insert(sub)
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: isExpanded ? "chevron.down" : "chevron.right")
                                .font(.system(size: 9, weight: .semibold))
                                .foregroundColor(.secondary)
                                .frame(width: 10)
                            Image(systemName: isExpanded ? "folder.fill" : "folder")
                                .font(.caption)
                                .foregroundColor(.accentColor)
                            Text(displayName)
                                .font(.system(.caption, design: .monospaced))
                                .lineLimit(1)
                            Spacer()
                        }
                        .padding(.leading, CGFloat(depth) * 12 + 4)
                        .padding(.vertical, 5)
                        .padding(.trailing, 4)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button {
                            targetFolderForNewItem = sub
                            newFileName = ""
                            showNewFileAlert = true
                        } label: {
                            Label("New File Here", systemImage: "doc.badge.plus")
                        }
                        Button {
                            targetFolderForNewItem = sub
                            newFolderName = ""
                            showNewFolderAlert = true
                        } label: {
                            Label("New Subfolder", systemImage: "folder.badge.plus")
                        }
                        Divider()
                        Button(role: .destructive) {
                            workspace.deleteFolder(relativePath: sub)
                        } label: {
                            Label("Delete Folder", systemImage: "trash")
                        }
                    }

                    if isExpanded {
                        explorerRows(in: sub, depth: depth + 1)
                    }
                }

                ForEach(folderFiles) { file in
                    let isActive = file.id == activeFile?.id
                    Button {
                        workspace.openFile(id: file.id)
                        if isCompactWidth {
                            withAnimation(.easeInOut(duration: 0.16)) {
                                showExplorer = false
                            }
                        }
                    } label: {
                        HStack(spacing: 5) {
                            Spacer().frame(width: 10)
                            Image(systemName: "doc.text")
                                .font(.caption2)
                                .foregroundColor(isActive ? .accentColor : .secondary)
                            Text(file.name)
                                .font(.system(.caption, design: .monospaced).weight(isActive ? .semibold : .regular))
                                .lineLimit(1)
                            Spacer()
                        }
                        .padding(.leading, CGFloat(depth) * 12 + 4)
                        .padding(.vertical, 5)
                        .padding(.trailing, 4)
                        .background(isActive ? Color.accentColor.opacity(0.16) : Color.clear)
                        .foregroundColor(isActive ? .accentColor : .primary)
                        .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button {
                            workspace.openFile(id: file.id)
                        } label: {
                            Label("Open in Tab", systemImage: "arrow.up.right.square")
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
                        Divider()
                        Button(role: .destructive) {
                            workspace.deleteFile(id: file.id)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            }
        )
    }

    private var fileTabBar: some View {
        HStack(spacing: 0) {
            Button {
                withAnimation(.easeInOut(duration: 0.18)) {
                    showExplorer.toggle()
                }
            } label: {
                Image(systemName: "sidebar.left")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(showExplorer ? .accentColor : .secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
            }
            .accessibilityLabel("Toggle Explorer")

            Divider()
                .frame(height: 18)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4) {
                    ForEach(workspace.openFiles) { file in
                        let isActive = file.id == activeFile?.id
                        HStack(spacing: 3) {
                            Button {
                                workspace.activeFileID = file.id
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "doc.text")
                                        .font(.caption2)
                                    Text(file.name)
                                        .font(.system(.caption, design: .monospaced).weight(isActive ? .semibold : .regular))
                                        .lineLimit(1)
                                }
                            }
                            .buttonStyle(.plain)

                            Button {
                                workspace.closeTab(id: file.id)
                            } label: {
                                Image(systemName: "xmark")
                                    .font(.system(size: 9, weight: .bold))
                                    .foregroundColor(.secondary)
                                    .padding(2)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("Close \(file.name)")
                        }
                        .padding(.leading, 8)
                        .padding(.trailing, 4)
                        .padding(.vertical, 4)
                        .background(isActive ? Color.accentColor.opacity(0.18) : Color.secondary.opacity(0.1))
                        .foregroundColor(isActive ? .accentColor : .primary)
                        .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                        .contextMenu {
                            Button {
                                workspace.closeTab(id: file.id)
                            } label: {
                                Label("Close Tab", systemImage: "xmark")
                            }
                            Button {
                                workspace.closeOtherTabs(keeping: file.id)
                            } label: {
                                Label("Close Other Tabs", systemImage: "xmark.square")
                            }
                            Divider()
                            Button {
                                try? file.content.write(to: file.url, atomically: true, encoding: .utf8)
                                if UIApplication.shared.supportsMultipleScenes {
                                    openWindow(id: "standalone-app", value: file.relativePath)
                                } else {
                                    ShmorthLaunchRouter.shared.launchStandalone(filename: file.relativePath)
                                }
                            } label: {
                                Label("Launch in App Window", systemImage: "macwindow.badge.plus")
                            }
                            Button {
                                shortcutFileForSheet = file
                            } label: {
                                Label("Add to Home Screen", systemImage: "plus.app")
                            }
                            ShareLink(item: file.url) {
                                Label("Share", systemImage: "square.and.arrow.up")
                            }
                            Button {
                                renameText = file.name
                                renamingFile = file
                            } label: {
                                Label("Rename", systemImage: "pencil")
                            }
                        }
                    }
                }
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
            }

            Divider()
                .frame(height: 18)

            Button {
                showFileImporter = true
            } label: {
                Image(systemName: "folder")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
            }
            .accessibilityLabel("Open File")

            Button {
                newFileName = ""
                showNewFileAlert = true
            } label: {
                Image(systemName: "plus")
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
            }
            .accessibilityLabel("New File")
        }
        .background(Color(uiColor: .secondarySystemBackground))
    }

    private var editorToolbar: some View {
        HStack(spacing: 6) {
            if let file = activeFile {
                Button {
                    session.runFile(file, resetBeforeRun: false)
                } label: {
                    Label("Run", systemImage: "play.fill")
                        .font(.caption2.weight(.semibold))
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.mini)

                Button {
                    session.runFile(file, resetBeforeRun: true)
                } label: {
                    Label(isCompactWidth ? "Reset" : "Reset & Run", systemImage: "arrow.counterclockwise")
                        .font(.caption2.weight(.medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)

                Button {
                    withAnimation(.easeInOut(duration: 0.18)) {
                        showSearchBar.toggle()
                    }
                } label: {
                    Image(systemName: "magnifyingglass")
                        .font(.caption2.weight(.medium))
                }
                .buttonStyle(.bordered)
                .tint(showSearchBar ? .accentColor : .secondary)
                .controlSize(.mini)
                .accessibilityLabel("Find and Replace")

                Button {
                    try? file.content.write(to: file.url, atomically: true, encoding: .utf8)
                    if UIApplication.shared.supportsMultipleScenes {
                        openWindow(id: "standalone-app", value: file.relativePath)
                    } else {
                        ShmorthLaunchRouter.shared.launchStandalone(filename: file.relativePath)
                    }
                } label: {
                    Image(systemName: "macwindow.badge.plus")
                        .font(.caption2.weight(.medium))
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
                .accessibilityLabel("Launch in App Window")

                if isCompactWidth {
                    Menu {
                        Button {
                            shortcutFileForSheet = file
                        } label: {
                            Label("Add to Home Screen", systemImage: "plus.app")
                        }
                        ShareLink(item: file.url) {
                            Label("Share File", systemImage: "square.and.arrow.up")
                        }
                    } label: {
                        Image(systemName: "ellipsis")
                            .font(.caption2.weight(.semibold))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                    .accessibilityLabel("More File Actions")
                } else {
                    Button {
                        shortcutFileForSheet = file
                    } label: {
                        Image(systemName: "plus.app")
                            .font(.caption2.weight(.medium))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                    .accessibilityLabel("Add to Home Screen")

                    ShareLink(item: file.url) {
                        Image(systemName: "square.and.arrow.up")
                            .font(.caption2.weight(.medium))
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                }
            }

            Spacer(minLength: 4)

            Text(isCompactWidth ? "\(cursorInfo.line):\(cursorInfo.column)" : "Ln \(cursorInfo.line), Col \(cursorInfo.column)")
                .font(.system(.caption2, design: .monospaced))
                .foregroundColor(.secondary)
                .lineLimit(1)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(uiColor: .secondarySystemBackground))
    }

    private func findRanges(in content: String) -> [NSRange] {
        guard !searchQuery.isEmpty else { return [] }
        let nsText = content as NSString
        let options: NSString.CompareOptions = matchCase ? [] : [.caseInsensitive]
        var ranges: [NSRange] = []
        var searchRange = NSRange(location: 0, length: nsText.length)
        while searchRange.location < nsText.length {
            let found = nsText.range(of: searchQuery, options: options, range: searchRange)
            if found.location == NSNotFound { break }
            ranges.append(found)
            let nextLoc = found.location + max(1, found.length)
            searchRange = NSRange(location: nextLoc, length: nsText.length - nextLoc)
        }
        return ranges
    }

    private func replaceActive(in file: WorkspaceFile, matches: [NSRange]) {
        guard !matches.isEmpty else { return }
        let idx = min(activeMatchIndex, matches.count - 1)
        let nsText = file.content as NSString
        let updated = nsText.replacingCharacters(in: matches[idx], with: replaceText)
        workspace.updateContent(updated, for: file.id)
        if activeMatchIndex >= max(0, matches.count - 1) {
            activeMatchIndex = 0
        }
    }

    private func replaceAll(in file: WorkspaceFile) {
        guard !searchQuery.isEmpty else { return }
        let options: String.CompareOptions = matchCase ? [] : [.caseInsensitive]
        let updated = file.content.replacingOccurrences(of: searchQuery, with: replaceText, options: options)
        workspace.updateContent(updated, for: file.id)
        activeMatchIndex = 0
    }

    private func findReplaceBar(for file: WorkspaceFile) -> some View {
        let matches = findRanges(in: file.content)
        let count = matches.count
        let displayIdx = count == 0 ? 0 : (min(activeMatchIndex, count - 1) + 1)

        return VStack(spacing: 6) {
            HStack(spacing: 6) {
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) {
                        showReplaceRow.toggle()
                    }
                } label: {
                    Image(systemName: showReplaceRow ? "chevron.down" : "chevron.right")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)
                        .frame(width: 20, height: 24)
                }
                .accessibilityLabel("Toggle Replace")

                TextField("Find...", text: $searchQuery)
                    .textFieldStyle(.roundedBorder)
                    .font(.system(.caption, design: .monospaced))
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .onChange(of: searchQuery) { _ in
                        activeMatchIndex = 0
                    }

                Text(searchQuery.isEmpty ? "" : "\(displayIdx)/\(count)")
                    .font(.system(.caption2, design: .monospaced))
                    .foregroundColor(count == 0 && !searchQuery.isEmpty ? .red : .secondary)
                    .frame(minWidth: 42, alignment: .trailing)

                Button {
                    guard count > 0 else { return }
                    activeMatchIndex = (activeMatchIndex - 1 + count) % count
                } label: {
                    Image(systemName: "chevron.up")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
                .disabled(count == 0)
                .accessibilityLabel("Previous Match")

                Button {
                    guard count > 0 else { return }
                    activeMatchIndex = (activeMatchIndex + 1) % count
                } label: {
                    Image(systemName: "chevron.down")
                        .font(.caption.weight(.semibold))
                }
                .buttonStyle(.bordered)
                .controlSize(.mini)
                .disabled(count == 0)
                .accessibilityLabel("Next Match")

                Toggle("Aa", isOn: $matchCase)
                    .toggleStyle(.button)
                    .controlSize(.mini)
                    .accessibilityLabel("Match Case")

                Button {
                    showSearchBar = false
                    showReplaceRow = false
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }

            if showReplaceRow {
                HStack(spacing: 8) {
                    Spacer().frame(width: 20)

                    TextField("Replace with...", text: $replaceText)
                        .textFieldStyle(.roundedBorder)
                        .font(.system(.caption, design: .monospaced))
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()

                    Button("Replace") {
                        replaceActive(in: file, matches: matches)
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.mini)
                    .disabled(count == 0)

                    Button("All") {
                        replaceAll(in: file)
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.mini)
                    .disabled(count == 0)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(Color(uiColor: .secondarySystemBackground))
    }

    private var autocompleteBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 5) {
                ForEach(completions) { word in
                    Button {
                        pendingInsertion = CompletionInsertion(
                            word: word.name,
                            range: cursorInfo.tokenRange
                        )
                    } label: {
                        HStack(spacing: 4) {
                            Text(word.name)
                                .font(.system(.caption2, design: .monospaced).weight(.semibold))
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
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3.5)
                        .background(Color.secondary.opacity(0.12))
                        .clipShape(RoundedRectangle(cornerRadius: 5, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button {
                            onLookupDoc(word.name)
                        } label: {
                            Label("Shmorth Doc: \(word.name)", systemImage: "book")
                        }
                    }
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
        }
        .background(Color(uiColor: .secondarySystemBackground))
    }

    private func jumpToError(_ err: ShmorthErrorInfo) {
        if let filePath = err.file,
           let target = workspace.files.first(where: {
               $0.relativePath == filePath || $0.name == filePath
           }) {
            workspace.openFile(id: target.id)
        }
        if let line = err.line {
            DispatchQueue.main.async {
                pendingJump = EditorJumpRequest(line: line)
            }
        }
    }

    private func runStatusBar(_ status: (text: String, isError: Bool)) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: status.isError ? "exclamationmark.triangle.fill" : "terminal")
                    .font(.caption)
                    .foregroundColor(status.isError ? .red : .green)
                Text(status.text.replacingOccurrences(of: "\n", with: " "))
                    .font(.system(.caption, design: .monospaced))
                    .foregroundColor(status.isError ? .red : .primary)
                    .lineLimit(2)
                Spacer()
                if status.isError, let err = session.lastError {
                    if err.file != nil || err.line != nil {
                        let label: String = {
                            let name = err.file.map { ($0 as NSString).lastPathComponent } ?? ""
                            if !name.isEmpty, let l = err.line { return "\(name):\(l)" }
                            if !name.isEmpty { return name }
                            if let l = err.line { return "Ln \(l)" }
                            return ""
                        }()
                        Button {
                            jumpToError(err)
                        } label: {
                            Text(label)
                                .font(.system(.caption2, design: .monospaced).weight(.semibold))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(Color.red.opacity(0.2))
                                .foregroundColor(.red)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Jump to \(label)")
                    }
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) {
                            showTraceback.toggle()
                        }
                    } label: {
                        Image(systemName: showTraceback ? "chevron.down" : "chevron.up")
                            .font(.caption2.weight(.semibold))
                            .foregroundColor(.red)
                    }
                    .accessibilityLabel("Toggle Traceback")
                }
            }

            if status.isError, showTraceback, let err = session.lastError {
                VStack(alignment: .leading, spacing: 4) {
                    if let hint = err.hint {
                        Text("Hint: \(hint)")
                            .font(.system(.caption2, design: .monospaced))
                            .foregroundColor(.orange)
                    }
                    if !err.traceback.isEmpty {
                        Text("Traceback (most recent call first):")
                            .font(.system(.caption2, design: .monospaced).weight(.semibold))
                            .foregroundColor(.secondary)
                        ForEach(Array(err.traceback.enumerated()), id: \.offset) { idx, frame in
                            Text("  #\(idx) \(frame)")
                                .font(.system(.caption2, design: .monospaced))
                                .foregroundColor(.primary)
                        }
                    }
                    let stackText = err.stackSnapshot.isEmpty
                        ? "<empty>"
                        : err.stackSnapshot.map(session.formatCell).joined(separator: " ")
                    Text("Stack: [\(stackText)]")
                        .font(.system(.caption2, design: .monospaced))
                        .foregroundColor(.secondary)
                }
                .padding(8)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color(uiColor: .systemBackground).opacity(0.75))
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(status.isError ? Color.red.opacity(0.1) : Color(uiColor: .secondarySystemBackground))
        .onTapGesture {
            if status.isError, session.lastError != nil {
                withAnimation(.easeInOut(duration: 0.15)) {
                    showTraceback.toggle()
                }
            }
        }
    }
}
