import Foundation

struct WorkspaceFile: Identifiable, Equatable {
    let id: UUID
    var name: String
    var content: String
    var url: URL
}

@MainActor
final class WorkspaceStore: ObservableObject {
    @Published private(set) var files: [WorkspaceFile] = []
    @Published var activeFileID: UUID?

    static var defaultWorkspaceURL: URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
    }

    private let workspaceURL: URL

    init(workspaceURL: URL = WorkspaceStore.defaultWorkspaceURL) {
        self.workspaceURL = workspaceURL
        loadFromDisk()
    }

    var activeFile: WorkspaceFile? {
        guard let activeFileID else { return files.first }
        return files.first { $0.id == activeFileID } ?? files.first
    }

    func loadFromDisk() {
        let fm = FileManager.default
        if !fm.fileExists(atPath: workspaceURL.path) {
            try? fm.createDirectory(at: workspaceURL, withIntermediateDirectories: true)
        }

        let urls = (try? fm.contentsOfDirectory(
            at: workspaceURL,
            includingPropertiesForKeys: [.contentModificationDateKey],
            options: [.skipsHiddenFiles]
        )) ?? []

        let sthURLs = urls
            .filter { $0.pathExtension.lowercased() == "sth" }
            .sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }

        if sthURLs.isEmpty {
            copyBundledStarterFiles()
            return
        }

        files = sthURLs.compactMap { url in
            guard let content = try? String(contentsOf: url, encoding: .utf8) else { return nil }
            return WorkspaceFile(id: UUID(), name: url.lastPathComponent, content: content, url: url)
        }

        if files.isEmpty {
            copyBundledStarterFiles()
        } else if activeFileID == nil || !files.contains(where: { $0.id == activeFileID }) {
            activeFileID = files.first?.id
        }
    }

    private func copyBundledStarterFiles() {
        let bundled = (Bundle.main.urls(forResourcesWithExtension: "sth", subdirectory: "StarterFiles")
            ?? Bundle.main.urls(forResourcesWithExtension: "sth", subdirectory: nil)
            ?? [])
            .sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }

        files = []
        for srcURL in bundled {
            let destURL = workspaceURL.appendingPathComponent(srcURL.lastPathComponent)
            if !FileManager.default.fileExists(atPath: destURL.path) {
                try? FileManager.default.copyItem(at: srcURL, to: destURL)
            }
            if let content = try? String(contentsOf: destURL, encoding: .utf8) {
                files.append(WorkspaceFile(id: UUID(), name: destURL.lastPathComponent, content: content, url: destURL))
            }
        }

        if files.isEmpty {
            let fallback = writeNewFile(name: "main.sth", content: "\\ main.sth\n")
            activeFileID = fallback.id
        } else {
            activeFileID = files.first(where: { $0.name == "ui-demo.sth" })?.id ?? files.first?.id
        }
    }

    @discardableResult
    private func writeNewFile(name: String, content: String) -> WorkspaceFile {
        let normalized = Self.normalizeFilename(name)
        let url = workspaceURL.appendingPathComponent(normalized)
        try? content.write(to: url, atomically: true, encoding: .utf8)
        let file = WorkspaceFile(id: UUID(), name: normalized, content: content, url: url)
        files.append(file)
        files.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        return file
    }

    func createFile(named rawName: String, initialContent: String = "\\ New shmorth file\n") {
        var candidate = Self.normalizeFilename(rawName)
        let base = (candidate as NSString).deletingPathExtension
        var counter = 2
        while files.contains(where: { $0.name.caseInsensitiveCompare(candidate) == .orderedSame }) {
            candidate = "\(base)-\(counter).sth"
            counter += 1
        }
        let file = writeNewFile(name: candidate, content: initialContent)
        activeFileID = file.id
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
        guard !newName.isEmpty,
              !files.contains(where: { $0.id != id && $0.name.caseInsensitiveCompare(newName) == .orderedSame }) else {
            return
        }
        let oldURL = files[index].url
        let newURL = workspaceURL.appendingPathComponent(newName)
        do {
            try FileManager.default.moveItem(at: oldURL, to: newURL)
            files[index].name = newName
            files[index].url = newURL
            files.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        } catch {
            try? files[index].content.write(to: newURL, atomically: true, encoding: .utf8)
            try? FileManager.default.removeItem(at: oldURL)
            files[index].name = newName
            files[index].url = newURL
        }
    }

    func duplicateFile(id: UUID) {
        guard let file = files.first(where: { $0.id == id }) else { return }
        let base = (file.name as NSString).deletingPathExtension
        createFile(named: "\(base)-copy.sth", initialContent: file.content)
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
            activeFileID = existing.id
            return
        }

        let content = try String(contentsOf: sourceURL, encoding: .utf8)
        createFile(named: sourceURL.lastPathComponent, initialContent: content)
    }

    func deleteFile(id: UUID) {
        guard files.count > 1,
              let index = files.firstIndex(where: { $0.id == id }) else {
            return
        }
        let removed = files.remove(at: index)
        try? FileManager.default.removeItem(at: removed.url)
        if activeFileID == id {
            activeFileID = files.first?.id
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
