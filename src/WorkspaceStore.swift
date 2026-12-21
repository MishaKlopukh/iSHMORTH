import Foundation

struct WorkspaceFile: Identifiable, Equatable {
    let id: UUID
    var name: String
    var relativePath: String
    var content: String
    var url: URL

    var folderPath: String {
        let dir = (relativePath as NSString).deletingLastPathComponent
        return dir == "." ? "" : dir
    }
}

@MainActor
final class WorkspaceStore: ObservableObject {
    @Published private(set) var files: [WorkspaceFile] = []
    @Published private(set) var folders: [String] = []
    @Published var openFileIDs: [UUID] = []
    @Published var activeFileID: UUID?

    static var defaultWorkspaceURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
    }

    let workspaceURL: URL

    init(workspaceURL: URL = WorkspaceStore.defaultWorkspaceURL) {
        self.workspaceURL = workspaceURL
        loadFromDisk()
    }

    var activeFile: WorkspaceFile? {
        guard let activeFileID else { return openFiles.first }
        return files.first { $0.id == activeFileID } ?? openFiles.first
    }

    var openFiles: [WorkspaceFile] {
        openFileIDs.compactMap { id in files.first { $0.id == id } }
    }

    func openFile(id: UUID) {
        guard files.contains(where: { $0.id == id }) else { return }
        if !openFileIDs.contains(id) {
            openFileIDs.append(id)
        }
        activeFileID = id
    }

    func closeTab(id: UUID) {
        guard let idx = openFileIDs.firstIndex(of: id) else { return }
        openFileIDs.remove(at: idx)
        if activeFileID == id {
            if idx < openFileIDs.count {
                activeFileID = openFileIDs[idx]
            } else {
                activeFileID = openFileIDs.last
            }
        }
    }

    func closeOtherTabs(keeping id: UUID) {
        guard openFileIDs.contains(id) else { return }
        openFileIDs = [id]
        activeFileID = id
    }

    func loadFromDisk() {
        let fm = FileManager.default
        if !fm.fileExists(atPath: workspaceURL.path) {
            try? fm.createDirectory(at: workspaceURL, withIntermediateDirectories: true)
        }

        let oldByPath = Dictionary(uniqueKeysWithValues: files.map { ($0.relativePath, $0.id) })
        var foundFiles: [WorkspaceFile] = []
        var foundFolders: Set<String> = []

        if let enumerator = fm.enumerator(
            at: workspaceURL,
            includingPropertiesForKeys: [.isDirectoryKey],
            options: [.skipsHiddenFiles]
        ) {
            let rootPath = workspaceURL.standardizedFileURL.path
            for case let url as URL in enumerator {
                let fullPath = url.standardizedFileURL.path
                guard fullPath.hasPrefix(rootPath) else { continue }
                var rel = String(fullPath.dropFirst(rootPath.count))
                if rel.hasPrefix("/") { rel.removeFirst() }
                guard !rel.isEmpty else { continue }

                let isDir = (try? url.resourceValues(forKeys: [.isDirectoryKey]).isDirectory) ?? false
                if isDir {
                    foundFolders.insert(rel)
                } else if url.pathExtension.lowercased() == "sth" {
                    if let content = try? String(contentsOf: url, encoding: .utf8) {
                        let id = oldByPath[rel] ?? UUID()
                        foundFiles.append(WorkspaceFile(
                            id: id,
                            name: url.lastPathComponent,
                            relativePath: rel,
                            content: content,
                            url: url
                        ))
                    }
                }
            }
        }

        if foundFiles.isEmpty {
            copyBundledStarterFiles()
            return
        }

        files = foundFiles.sorted {
            $0.relativePath.localizedCaseInsensitiveCompare($1.relativePath) == .orderedAscending
        }
        folders = foundFolders.sorted {
            $0.localizedCaseInsensitiveCompare($1) == .orderedAscending
        }

        // Preserve valid open tabs; on first load, open active file or first file
        openFileIDs = openFileIDs.filter { id in files.contains { $0.id == id } }
        if openFileIDs.isEmpty {
            let initial = files.first(where: { $0.name == "notes-app.sth" })
                ?? files.first(where: { $0.name == "ui-demo.sth" })
                ?? files.first
            if let initial {
                openFileIDs = [initial.id]
                activeFileID = initial.id
            }
        } else if activeFileID == nil || !openFileIDs.contains(activeFileID!) {
            activeFileID = openFileIDs.first
        }
    }

    private func copyBundledStarterFiles() {
        let bundled = (Bundle.main.urls(forResourcesWithExtension: "sth", subdirectory: "StarterFiles")
            ?? Bundle.main.urls(forResourcesWithExtension: "sth", subdirectory: nil)
            ?? [])
            .sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }

        files = []
        folders = []
        for srcURL in bundled {
            let destURL = workspaceURL.appendingPathComponent(srcURL.lastPathComponent)
            if !FileManager.default.fileExists(atPath: destURL.path) {
                try? FileManager.default.copyItem(at: srcURL, to: destURL)
            }
            if let content = try? String(contentsOf: destURL, encoding: .utf8) {
                files.append(WorkspaceFile(
                    id: UUID(),
                    name: destURL.lastPathComponent,
                    relativePath: destURL.lastPathComponent,
                    content: content,
                    url: destURL
                ))
            }
        }

        if files.isEmpty {
            let fallback = writeNewFile(name: "main.sth", content: "\\ main.sth\n", folder: "")
            openFileIDs = [fallback.id]
            activeFileID = fallback.id
        } else {
            let initial = files.first(where: { $0.name == "ui-demo.sth" }) ?? files.first!
            openFileIDs = [initial.id]
            activeFileID = initial.id
        }
    }

    @discardableResult
    private func writeNewFile(name: String, content: String, folder: String) -> WorkspaceFile {
        let normalized = Self.normalizeFilename(name)
        let dirURL = folder.isEmpty ? workspaceURL : workspaceURL.appendingPathComponent(folder, isDirectory: true)
        try? FileManager.default.createDirectory(at: dirURL, withIntermediateDirectories: true)
        let url = dirURL.appendingPathComponent(normalized)
        let rel = folder.isEmpty ? normalized : "\(folder)/\(normalized)"
        try? content.write(to: url, atomically: true, encoding: .utf8)
        let file = WorkspaceFile(id: UUID(), name: normalized, relativePath: rel, content: content, url: url)
        files.append(file)
        files.sort { $0.relativePath.localizedCaseInsensitiveCompare($1.relativePath) == .orderedAscending }
        if !folder.isEmpty && !folders.contains(folder) {
            folders.append(folder)
            folders.sort { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        }
        return file
    }

    func createFile(named rawName: String, initialContent: String = "\\ New shmorth file\n", in folder: String = "") {
        var candidate = Self.normalizeFilename(rawName)
        let base = (candidate as NSString).deletingPathExtension
        var counter = 2
        while files.contains(where: {
            $0.folderPath == folder && $0.name.caseInsensitiveCompare(candidate) == .orderedSame
        }) {
            candidate = "\(base)-\(counter).sth"
            counter += 1
        }
        let file = writeNewFile(name: candidate, content: initialContent, folder: folder)
        openFile(id: file.id)
    }

    func createFolder(named rawName: String, in parentFolder: String = "") {
        let clean = rawName
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "/", with: "-")
        guard !clean.isEmpty else { return }
        let rel = parentFolder.isEmpty ? clean : "\(parentFolder)/\(clean)"
        let url = workspaceURL.appendingPathComponent(rel, isDirectory: true)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        if !folders.contains(rel) {
            folders.append(rel)
            folders.sort { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
        }
    }

    func deleteFolder(relativePath: String) {
        let url = workspaceURL.appendingPathComponent(relativePath, isDirectory: true)
        try? FileManager.default.removeItem(at: url)
        loadFromDisk()
    }

    func updateContent(_ newContent: String, for id: UUID) {
        guard let index = files.firstIndex(where: { $0.id == id }) else { return }
        guard files[index].content != newContent else { return }
        files[index].content = newContent
        try? newContent.write(to: files[index].url, atomically: true, encoding: .utf8)
    }

    func renameFile(id: UUID, to rawName: String) {
        guard let index = files.firstIndex(where: { $0.id == id }) else { return }
        let newName = Self.normalizeFilename(rawName)
        let folder = files[index].folderPath
        guard !newName.isEmpty,
              !files.contains(where: {
                  $0.id != id && $0.folderPath == folder && $0.name.caseInsensitiveCompare(newName) == .orderedSame
              }) else {
            return
        }
        let oldURL = files[index].url
        let dirURL = folder.isEmpty ? workspaceURL : workspaceURL.appendingPathComponent(folder, isDirectory: true)
        let newURL = dirURL.appendingPathComponent(newName)
        let newRel = folder.isEmpty ? newName : "\(folder)/\(newName)"
        do {
            try FileManager.default.moveItem(at: oldURL, to: newURL)
        } catch {
            try? files[index].content.write(to: newURL, atomically: true, encoding: .utf8)
            try? FileManager.default.removeItem(at: oldURL)
        }
        files[index].name = newName
        files[index].relativePath = newRel
        files[index].url = newURL
        files.sort { $0.relativePath.localizedCaseInsensitiveCompare($1.relativePath) == .orderedAscending }
    }

    func duplicateFile(id: UUID) {
        guard let file = files.first(where: { $0.id == id }) else { return }
        let base = (file.name as NSString).deletingPathExtension
        createFile(named: "\(base)-copy.sth", initialContent: file.content, in: file.folderPath)
    }

    func importFile(from sourceURL: URL) throws {
        let accessed = sourceURL.startAccessingSecurityScopedResource()
        defer {
            if accessed {
                sourceURL.stopAccessingSecurityScopedResource()
            }
        }

        let standardizedSource = sourceURL.standardizedFileURL
        if let existing = files.first(where: { $0.url.standardizedFileURL == standardizedSource }) {
            let reloaded = try String(contentsOf: existing.url, encoding: .utf8)
            updateContent(reloaded, for: existing.id)
            openFile(id: existing.id)
            return
        }

        let content = try String(contentsOf: sourceURL, encoding: .utf8)
        createFile(named: sourceURL.lastPathComponent, initialContent: content)
    }

    func deleteFile(id: UUID) {
        guard let index = files.firstIndex(where: { $0.id == id }) else { return }
        let removed = files.remove(at: index)
        try? FileManager.default.removeItem(at: removed.url)
        closeTab(id: id)
    }

    func reloadFile(id: UUID) {
        guard let index = files.firstIndex(where: { $0.id == id }) else { return }
        if let fresh = try? String(contentsOf: files[index].url, encoding: .utf8) {
            files[index].content = fresh
        }
    }

    private static func normalizeFilename(_ raw: String) -> String {
        let cleaned = raw
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "/", with: "-")
        let base = cleaned.isEmpty ? "untitled" : cleaned
        return base.lowercased().hasSuffix(".sth") ? base : "\(base).sth"
    }
}
