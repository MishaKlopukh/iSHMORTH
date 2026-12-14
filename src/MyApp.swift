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
    }
}
