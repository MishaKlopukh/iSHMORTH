import SwiftUI

@main
struct MyApp: App {
    @Environment(\.scenePhase) private var scenePhase

    init() {
        ShmorthNotificationManager.shared.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { url in
                    if url.scheme?.lowercased() == "ishmorth",
                       url.host?.lowercased() == "run",
                       let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
                       let file = components.queryItems?.first(where: { $0.name == "file" })?.value,
                       !file.isEmpty {
                        ShmorthLaunchRouter.shared.launchStandalone(filename: file)
                    } else {
                        ShmorthLifecycleManager.shared.handleOpenURL(url)
                    }
                }
        }
        .onChange(of: scenePhase) { newPhase in
            switch newPhase {
            case .active:
                ShmorthLifecycleManager.shared.handleForeground()
            case .background:
                ShmorthLifecycleManager.shared.handleBackground()
            default:
                break
            }
        }

        WindowGroup(id: "standalone-app", for: String.self) { $filename in
            StandaloneAppWindow(filename: filename)
        }

        WindowGroup("Shmorth Book & Lab", id: "learning-center") {
            LearningCenterWindow(isInlineFullWindow: false)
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
            onAction: { xt in
                session.executeXT(xt)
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
