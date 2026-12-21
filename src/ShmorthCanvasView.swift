import Foundation
import Shmorth
import SwiftUI

enum ShmorthDrawCmd: Identifiable {
    case line(id: Int64, x1: Double, y1: Double, x2: Double, y2: Double, color: String, width: Double)
    case rect(id: Int64, x: Double, y: Double, w: Double, h: Double, color: String, filled: Bool, width: Double)
    case circle(id: Int64, cx: Double, cy: Double, r: Double, color: String, filled: Bool, width: Double)
    case text(id: Int64, x: Double, y: Double, content: String, color: String, size: Double)

    var id: Int64 {
        switch self {
        case .line(let id, _, _, _, _, _, _),
             .rect(let id, _, _, _, _, _, _, _),
             .circle(let id, _, _, _, _, _, _),
             .text(let id, _, _, _, _, _):
            return id
        }
    }
}

@MainActor
final class ShmorthDrawStore: ObservableObject {
    @Published var title: String = "Drawing"
    @Published var isPresented: Bool = false
    @Published private(set) var commands: [ShmorthDrawCmd] = []
    private var nextID: Int64 = 1

    func clear() {
        commands.removeAll()
        nextID = 1
    }

    func append(_ cmd: ShmorthDrawCmd) {
        commands.append(cmd)
    }

    func allocateID() -> Int64 {
        let id = nextID
        nextID += 1
        return id
    }
}

private func makeCanvasVocabulary(_ name: String, doc: String, on vm: ShmorthVM) -> ShmorthVocab? {
    let savedCurrent = vm.rawContext.pointee.current
    vm.rawContext.pointee.current = nil
    let vocabVoc = vm.vocab(named: "VOCABULARY")
    vm.rawContext.pointee.current = vocabVoc?.raw ?? savedCurrent
    let vocabOpt = vm.vocab(named: name)
    if let head = vocabVoc?.raw.pointee.head, head.pointee.doc == nil {
        head.pointee.doc = UnsafePointer(strdup(doc))
    }
    vm.rawContext.pointee.current = savedCurrent
    return vocabOpt
}

@MainActor
func registerShmorthCanvasPrimitives(on vm: ShmorthVM, store: ShmorthDrawStore) {
    guard let canvas = makeCanvasVocabulary("CANVAS", doc: "( -- ) 2D vector drawing canvas", on: vm) else { return }

    vm.define("CLEAR", doc: "( -- ) Clear all drawing commands", in: canvas) { _ in
        MainActor.assumeIsolated { store.clear() }
    }

    vm.define("SHOW", doc: "( -- ) Present the 2D drawing canvas sheet", in: canvas) { _ in
        MainActor.assumeIsolated { store.isPresented = true }
    }

    vm.define("HIDE", doc: "( -- ) Dismiss the 2D drawing canvas sheet", in: canvas) { _ in
        MainActor.assumeIsolated { store.isPresented = false }
    }

    vm.define("TITLE", doc: "( cstr -- ) Set canvas sheet title", in: canvas) { vm in
        let t = try vm.popString()
        MainActor.assumeIsolated { store.title = t }
    }

    vm.define("LINE", doc: "( fx1 fy1 fx2 fy2 color fwidth -- ) Draw a line segment", in: canvas) { vm in
        let width = try vm.popReal()
        let color = try vm.popString()
        let y2 = try vm.popReal()
        let x2 = try vm.popReal()
        let y1 = try vm.popReal()
        let x1 = try vm.popReal()
        MainActor.assumeIsolated {
            store.append(.line(id: store.allocateID(), x1: x1, y1: y1, x2: x2, y2: y2, color: color, width: width))
        }
    }

    vm.define("RECT", doc: "( fx fy fw fh color fwidth -- ) Stroke a rectangle", in: canvas) { vm in
        let width = try vm.popReal()
        let color = try vm.popString()
        let h = try vm.popReal()
        let w = try vm.popReal()
        let y = try vm.popReal()
        let x = try vm.popReal()
        MainActor.assumeIsolated {
            store.append(.rect(id: store.allocateID(), x: x, y: y, w: w, h: h, color: color, filled: false, width: width))
        }
    }

    vm.define("FILL-RECT", doc: "( fx fy fw fh color -- ) Fill a rectangle", in: canvas) { vm in
        let color = try vm.popString()
        let h = try vm.popReal()
        let w = try vm.popReal()
        let y = try vm.popReal()
        let x = try vm.popReal()
        MainActor.assumeIsolated {
            store.append(.rect(id: store.allocateID(), x: x, y: y, w: w, h: h, color: color, filled: true, width: 0))
        }
    }

    vm.define("CIRCLE", doc: "( fcx fcy fr color fwidth -- ) Stroke a circle", in: canvas) { vm in
        let width = try vm.popReal()
        let color = try vm.popString()
        let r = try vm.popReal()
        let cy = try vm.popReal()
        let cx = try vm.popReal()
        MainActor.assumeIsolated {
            store.append(.circle(id: store.allocateID(), cx: cx, cy: cy, r: r, color: color, filled: false, width: width))
        }
    }

    vm.define("FILL-CIRCLE", doc: "( fcx fcy fr color -- ) Fill a circle", in: canvas) { vm in
        let color = try vm.popString()
        let r = try vm.popReal()
        let cy = try vm.popReal()
        let cx = try vm.popReal()
        MainActor.assumeIsolated {
            store.append(.circle(id: store.allocateID(), cx: cx, cy: cy, r: r, color: color, filled: true, width: 0))
        }
    }

    vm.define("TEXT", doc: "( fx fy cstr color fsize -- ) Draw text at (x, y)", in: canvas) { vm in
        let size = try vm.popReal()
        let color = try vm.popString()
        let content = try vm.popString()
        let y = try vm.popReal()
        let x = try vm.popReal()
        MainActor.assumeIsolated {
            store.append(.text(id: store.allocateID(), x: x, y: y, content: content, color: color, size: size))
        }
    }
}

struct ShmorthDrawCanvasSheet: View {
    @ObservedObject var store: ShmorthDrawStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Canvas { context, _ in
                for cmd in store.commands {
                    switch cmd {
                    case .line(_, let x1, let y1, let x2, let y2, let colorName, let width):
                        var path = Path()
                        path.move(to: CGPoint(x: x1, y: y1))
                        path.addLine(to: CGPoint(x: x2, y: y2))
                        context.stroke(path, with: .color(drawColor(colorName)), lineWidth: max(0.5, width))

                    case .rect(_, let x, let y, let w, let h, let colorName, let filled, let width):
                        let rect = CGRect(x: x, y: y, width: w, height: h)
                        let path = Path(rect)
                        if filled {
                            context.fill(path, with: .color(drawColor(colorName)))
                        } else {
                            context.stroke(path, with: .color(drawColor(colorName)), lineWidth: max(0.5, width))
                        }

                    case .circle(_, let cx, let cy, let r, let colorName, let filled, let width):
                        let rect = CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2)
                        let path = Path(ellipseIn: rect)
                        if filled {
                            context.fill(path, with: .color(drawColor(colorName)))
                        } else {
                            context.stroke(path, with: .color(drawColor(colorName)), lineWidth: max(0.5, width))
                        }

                    case .text(_, let x, let y, let content, let colorName, let size):
                        let resolved = context.resolve(
                            Text(content)
                                .font(.system(size: max(6, size)))
                                .foregroundColor(drawColor(colorName))
                        )
                        context.draw(resolved, at: CGPoint(x: x, y: y), anchor: .topLeading)
                    }
                }
            }
            .navigationTitle(store.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Clear") { store.clear() }
                }
            }
        }
    }

    private func drawColor(_ raw: String) -> Color {
        switch raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() {
        case "red": return .red
        case "green": return .green
        case "blue": return .blue
        case "yellow": return .yellow
        case "orange": return .orange
        case "purple": return .purple
        case "pink": return .pink
        case "teal": return .teal
        case "cyan": return .cyan
        case "gray", "grey": return .gray
        case "black": return .black
        case "white": return .white
        case "accent": return .accentColor
        default:
            let hex = raw.hasPrefix("#") ? String(raw.dropFirst()) : raw
            guard hex.count == 6, let value = UInt64(hex, radix: 16) else { return .primary }
            return Color(
                red: Double((value >> 16) & 0xFF) / 255.0,
                green: Double((value >> 8) & 0xFF) / 255.0,
                blue: Double(value & 0xFF) / 255.0
            )
        }
    }
}
