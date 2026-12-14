import AppIntents
import Foundation
import Shmorth

@MainActor
final class ShmorthLaunchRouter: ObservableObject {
    static let shared = ShmorthLaunchRouter()

    @Published var pendingFilename: String?
    @Published var isStandaloneActive = false

    private init() {}

    func launchStandalone(filename: String) {
        pendingFilename = filename
    }
}

enum ShmorthShortcutError: Swift.Error, CustomLocalizedStringResourceConvertible {
    case evaluationFailed(String)
    case fileNotFound(String)

    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .evaluationFailed(let message):
            return "Shmorth error: \(message)"
        case .fileNotFound(let name):
            return "File not found in Documents: \(name)"
        }
    }
}

private struct ShmorthFileOptionsProvider: DynamicOptionsProvider {
    func results() async throws -> [String] {
        let dir = await MainActor.run { WorkspaceStore.defaultWorkspaceURL }
        let urls = (try? FileManager.default.contentsOfDirectory(
            at: dir,
            includingPropertiesForKeys: nil,
            options: [.skipsHiddenFiles]
        )) ?? []
        return urls
            .filter { $0.pathExtension.lowercased() == "sth" }
            .map(\.lastPathComponent)
            .sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }
}

@MainActor
private func makeHeadlessShortcutVM() throws -> ShmorthVM {
    let workspaceURL = WorkspaceStore.defaultWorkspaceURL
    if !FileManager.default.fileExists(atPath: workspaceURL.path) {
        try? FileManager.default.createDirectory(at: workspaceURL, withIntermediateDirectories: true)
    }
    FileManager.default.changeCurrentDirectoryPath(workspaceURL.path)

    let vm = try ShmorthVM(registerBuiltins: true)
    if let fileio = vm.vocab(named: "FILEIO") {
        vm.define("INCLUDE", doc: "( \"filename\" -- ) Load and evaluate file", in: fileio) { vm in
            guard let filename = vm.nextToken(), !filename.isEmpty else {
                throw ShmorthError.syntax
            }
            let targetURL: URL
            if filename.hasPrefix("/") {
                targetURL = URL(fileURLWithPath: filename)
            } else {
                let candidate = workspaceURL.appendingPathComponent(filename)
                targetURL = FileManager.default.fileExists(atPath: candidate.path)
                    ? candidate
                    : URL(fileURLWithPath: filename)
            }
            try vm.load(url: targetURL)
        }
    }
    registerShmorthNotificationPrimitives(on: vm)
    return vm
}

struct EvalShmorthIntent: AppIntent {
    static let title: LocalizedStringResource = "Run Shmorth Code"
    static let description = IntentDescription("Evaluates shmorth code and returns its output.")

    @Parameter(title: "Code", default: "2 3 + .")
    var code: String

    func perform() async throws -> some IntentResult & ReturnsValue<String> & ProvidesDialog {
        let output: String = try await MainActor.run {
            let vm = try makeHeadlessShortcutVM()
            do {
                let captured = try vm.evalCapturingOutput(code)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                if !captured.isEmpty {
                    return captured
                }
                if let top = vm.peek() {
                    return String(top)
                }
                return "ok"
            } catch let error as ShmorthError {
                let detail = (error == .undefinedWord && !vm.currentToken.isEmpty)
                    ? "Undefined word '\(vm.currentToken)'"
                    : error.description
                throw ShmorthShortcutError.evaluationFailed(detail)
            }
        }
        return .result(value: output, dialog: "\(output)")
    }
}

struct RunShmorthFileIntent: AppIntent {
    static let title: LocalizedStringResource = "Run Shmorth File"
    static let description = IntentDescription("Loads and executes a .sth file from ShmorthWorkspace.")

    @Parameter(title: "File", optionsProvider: ShmorthFileOptionsProvider())
    var filename: String

    func perform() async throws -> some IntentResult & ReturnsValue<String> & ProvidesDialog {
        let output: String = try await MainActor.run {
            let fileURL = WorkspaceStore.defaultWorkspaceURL.appendingPathComponent(filename)
            guard FileManager.default.fileExists(atPath: fileURL.path) else {
                throw ShmorthShortcutError.fileNotFound(filename)
            }
            let source = try String(contentsOf: fileURL, encoding: .utf8)
            let vm = try makeHeadlessShortcutVM()
            do {
                let captured = try vm.evalCapturingOutput(source)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                if !captured.isEmpty {
                    return captured
                }
                if let top = vm.peek() {
                    return String(top)
                }
                return "ok"
            } catch let error as ShmorthError {
                let detail = (error == .undefinedWord && !vm.currentToken.isEmpty)
                    ? "Undefined word '\(vm.currentToken)'"
                    : error.description
                throw ShmorthShortcutError.evaluationFailed(detail)
            }
        }
        return .result(value: output, dialog: "\(output)")
    }
}

struct LaunchShmorthAppIntent: AppIntent {
    static let title: LocalizedStringResource = "Launch Shmorth App"
    static let description = IntentDescription("Opens a .sth file directly in iSHMORTH's pseudo-standalone UI Canvas.")
    static let openAppWhenRun: Bool = true

    @Parameter(title: "File", optionsProvider: ShmorthFileOptionsProvider())
    var filename: String

    func perform() async throws -> some IntentResult {
        try await MainActor.run {
            let fileURL = WorkspaceStore.defaultWorkspaceURL.appendingPathComponent(filename)
            guard FileManager.default.fileExists(atPath: fileURL.path) else {
                throw ShmorthShortcutError.fileNotFound(filename)
            }
            ShmorthLaunchRouter.shared.launchStandalone(filename: filename)
        }
        return .result()
    }
}

struct ShmorthShortcutsProvider: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: EvalShmorthIntent(),
            phrases: [
                "Run shmorth in \(.applicationName)",
                "Evaluate shmorth with \(.applicationName)"
            ],
            shortTitle: "Run Shmorth",
            systemImageName: "terminal"
        )
        AppShortcut(
            intent: RunShmorthFileIntent(),
            phrases: [
                "Run a shmorth file in \(.applicationName)"
            ],
            shortTitle: "Run File",
            systemImageName: "doc.text"
        )
        AppShortcut(
            intent: LaunchShmorthAppIntent(),
            phrases: [
                "Launch \(.applicationName) app",
                "Open shmorth app in \(.applicationName)"
            ],
            shortTitle: "Launch App",
            systemImageName: "rectangle.on.rectangle"
        )
    }
}
