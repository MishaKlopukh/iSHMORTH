import SwiftUI
import UIKit

struct ShmorthHomeScreenSheet: View {
    let filename: String
    @Environment(\.dismiss) private var dismiss
    @State private var copied = false

    private var launchURLString: String {
        let encoded = filename.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? filename
        return "ishmorth://run?file=\(encoded)"
    }

    private var displayName: String {
        let base = (filename as NSString).lastPathComponent
        return (base as NSString).deletingPathExtension
    }

    var body: some View {
        NavigationStack {
            List {
                Section("App Launch URL") {
                    Text(launchURLString)
                        .font(.system(.caption, design: .monospaced))
                        .textSelection(.enabled)

                    Button {
                        UIPasteboard.general.string = launchURLString
                        copied = true
                    } label: {
                        Label(
                            copied ? "Copied Launch URL!" : "Copy Launch URL",
                            systemImage: copied ? "checkmark.circle.fill" : "doc.on.doc"
                        )
                    }
                }

                Section("Add to Home Screen") {
                    Label("1. Open the Shortcuts app and tap +", systemImage: "1.circle.fill")
                    Label("2. Add \"Launch Shmorth App\" (pick \(filename)) OR \"Open URL\" with the link above", systemImage: "2.circle.fill")
                    Label("3. Tap the shortcut title → \"Add to Home Screen\", name it \"\(displayName)\"", systemImage: "3.circle.fill")

                    Button {
                        if let url = URL(string: "shortcuts://") {
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Open Shortcuts App", systemImage: "square.2.layers.3d.top.filled")
                    }
                }

                Section("Test Launcher Now") {
                    Button {
                        if let url = URL(string: launchURLString) {
                            dismiss()
                            UIApplication.shared.open(url)
                        }
                    } label: {
                        Label("Launch \"\(displayName)\" via URL", systemImage: "play.circle.fill")
                    }
                }
            }
            .navigationTitle("Home Screen Shortcut")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
