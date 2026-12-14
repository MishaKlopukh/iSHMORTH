import SwiftUI

@main
struct MyApp: App {
    init() {
        ShmorthNotificationManager.shared.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }

        WindowGroup(id: "standalone-app", for: String.self) { $filename in
            StandaloneAppWindow(filename: filename)
        }
    }
}

struct StandaloneAppWindow: View {
    let filename: String?
    @StateObject private var session = ShmorthSession()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ShmorthCanvasSheet(
            store: session.uiStore,
            isStandalone: true,
            onExitStandalone: {
                dismiss()
            },
            onAction: { code in
                session.evaluate(code)
            }
        )
        .onAppear {
            guard let filename, !filename.isEmpty else { return }
            let fileURL = WorkspaceStore.defaultWorkspaceURL.appendingPathComponent(filename)
            guard let source = try? String(contentsOf: fileURL, encoding: .utf8) else { return }
            session.resetVM()
            session.evaluate(source)
            session.uiStore.isPresented = false
        }
    }
}
