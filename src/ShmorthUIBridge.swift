import Foundation
import Shmorth
import SwiftUI

enum ShmorthUINode: Identifiable {
    case text(id: Int64, content: String, isHeader: Bool)
    case button(id: Int64, label: String, action: String)
    case toggle(id: Int64, label: String, isOn: Bool, action: String?)
    case slider(id: Int64, label: String, value: Double, min: Double, max: Double, action: String?)
    case field(id: Int64, placeholder: String, text: String, action: String?)
    case icon(id: Int64, systemName: String)
    case spacer(id: Int64)
    case divider(id: Int64)
    case vstack(id: Int64, children: [ShmorthUINode])
    case hstack(id: Int64, children: [ShmorthUINode])

    var id: Int64 {
        switch self {
        case .text(let id, _, _),
             .button(let id, _, _),
             .toggle(let id, _, _, _),
             .slider(let id, _, _, _, _, _),
             .field(let id, _, _, _),
             .icon(let id, _),
             .spacer(let id),
             .divider(let id),
             .vstack(let id, _),
             .hstack(let id, _):
            return id
        }
    }
}

@MainActor
final class ShmorthUIStore: ObservableObject {
    @Published var title: String = "Canvas"
    @Published var isPresented: Bool = false
    @Published private(set) var roots: [ShmorthUINode] = []

    private enum ContainerKind {
        case vstack
        case hstack
    }

    private var nextID: Int64 = 1
    private var containerStack: [(id: Int64, kind: ContainerKind, children: [ShmorthUINode])] = []

    func allocateID() -> Int64 {
        let id = nextID
        nextID += 1
        return id
    }

    func clear() {
        roots.removeAll()
        containerStack.removeAll()
        nextID = 1
    }

    func append(_ node: ShmorthUINode) {
        if containerStack.isEmpty {
            roots.append(node)
        } else {
            containerStack[containerStack.count - 1].children.append(node)
        }
    }

    func beginVStack() {
        containerStack.append((id: allocateID(), kind: .vstack, children: []))
    }

    func beginHStack() {
        containerStack.append((id: allocateID(), kind: .hstack, children: []))
    }

    func endContainer() {
        guard let frame = containerStack.popLast() else { return }
        let node: ShmorthUINode
        switch frame.kind {
        case .vstack:
            node = .vstack(id: frame.id, children: frame.children)
        case .hstack:
            node = .hstack(id: frame.id, children: frame.children)
        }
        append(node)
    }

    // MARK: - Lookup & Mutation

    private func updateNode(id: Int64, in list: inout [ShmorthUINode], transform: (inout ShmorthUINode) -> Void) -> Bool {
        for index in list.indices {
            if list[index].id == id {
                transform(&list[index])
                return true
            }
            switch list[index] {
            case .vstack(let containerID, var children):
                if updateNode(id: id, in: &children, transform: transform) {
                    list[index] = .vstack(id: containerID, children: children)
                    return true
                }
            case .hstack(let containerID, var children):
                if updateNode(id: id, in: &children, transform: transform) {
                    list[index] = .hstack(id: containerID, children: children)
                    return true
                }
            default:
                break
            }
        }
        return false
    }

    private func findNode(id: Int64, in list: [ShmorthUINode]) -> ShmorthUINode? {
        for node in list {
            if node.id == id { return node }
            switch node {
            case .vstack(_, let children), .hstack(_, let children):
                if let found = findNode(id: id, in: children) { return found }
            default:
                break
            }
        }
        return nil
    }

    func setText(id: Int64, _ value: String) {
        _ = updateNode(id: id, in: &roots) { node in
            switch node {
            case .text(let id, _, let isHeader):
                node = .text(id: id, content: value, isHeader: isHeader)
            case .button(let id, _, let action):
                node = .button(id: id, label: value, action: action)
            case .field(let id, let placeholder, _, let action):
                node = .field(id: id, placeholder: placeholder, text: value, action: action)
            case .toggle(let id, _, let isOn, let action):
                node = .toggle(id: id, label: value, isOn: isOn, action: action)
            default:
                break
            }
        }
    }

    func getText(id: Int64) -> String {
        guard let node = findNode(id: id, in: roots) else { return "" }
        switch node {
        case .text(_, let content, _): return content
        case .button(_, let label, _): return label
        case .field(_, _, let text, _): return text
        case .toggle(_, let label, _, _): return label
        case .slider(_, let label, _, _, _, _): return label
        default: return ""
        }
    }

    func setToggle(id: Int64, isOn: Bool) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .toggle(let id, let label, _, let action) = node {
                node = .toggle(id: id, label: label, isOn: isOn, action: action)
            }
        }
    }

    func setToggleAction(id: Int64, action: String) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .toggle(let id, let label, let isOn, _) = node {
                node = .toggle(id: id, label: label, isOn: isOn, action: action)
            }
        }
    }

    func getFlag(id: Int64) -> Bool {
        guard case .toggle(_, _, let isOn, _) = findNode(id: id, in: roots) else {
            return false
        }
        return isOn
    }

    func setSlider(id: Int64, value: Double) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .slider(let id, let label, _, let minVal, let maxVal, let action) = node {
                node = .slider(id: id, label: label, value: value, min: minVal, max: maxVal, action: action)
            }
        }
    }

    func setSliderAction(id: Int64, action: String) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .slider(let id, let label, let value, let minVal, let maxVal, _) = node {
                node = .slider(id: id, label: label, value: value, min: minVal, max: maxVal, action: action)
            }
        }
    }

    func getSliderValue(id: Int64) -> Double {
        guard case .slider(_, _, let value, _, _, _) = findNode(id: id, in: roots) else {
            return 0
        }
        return value
    }

    func setFieldText(id: Int64, text: String) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .field(let id, let placeholder, _, let action) = node {
                node = .field(id: id, placeholder: placeholder, text: text, action: action)
            }
        }
    }

    func setFieldAction(id: Int64, action: String) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .field(let id, let placeholder, let text, _) = node {
                node = .field(id: id, placeholder: placeholder, text: text, action: action)
            }
        }
    }
}

@MainActor
func registerShmorthUIPrimitives(
    on vm: ShmorthVM,
    store: ShmorthUIStore,
    runAction: @escaping @MainActor (String) -> Void
) {
    let savedCurrent = vm.rawContext.pointee.current
    vm.rawContext.pointee.current = nil
    let vocabVoc = vm.vocab(named: "VOCABULARY")
    vm.rawContext.pointee.current = vocabVoc?.raw ?? savedCurrent
    let uiOpt = vm.vocab(named: "UI")
    if let head = vocabVoc?.raw.pointee.head, head.pointee.doc == nil {
        head.pointee.doc = UnsafePointer(strdup("( -- ) SwiftUI canvas and UI control primitives"))
    }
    vm.rawContext.pointee.current = savedCurrent
    guard let ui = uiOpt else { return }

    vm.define("CLEAR", doc: "( -- ) Clear canvas nodes and containers", in: ui) { _ in
        MainActor.assumeIsolated { store.clear() }
    }

    vm.define("SHOW", doc: "( -- ) Present the SwiftUI canvas sheet", in: ui) { _ in
        MainActor.assumeIsolated { store.isPresented = true }
    }

    vm.define("HIDE", doc: "( -- ) Dismiss the SwiftUI canvas sheet", in: ui) { _ in
        MainActor.assumeIsolated { store.isPresented = false }
    }

    vm.define("TITLE", doc: "( cstr -- ) Set canvas navigation title", in: ui) { vm in
        let title = try vm.popString()
        MainActor.assumeIsolated { store.title = title }
    }

    vm.define("TEXT", doc: "( cstr -- id ) Add a body text label", in: ui) { vm in
        let content = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.text(id: id, content: content, isHeader: false))
            return id
        }
        try vm.push(id)
    }

    vm.define("HEADER", doc: "( cstr -- id ) Add a bold header label", in: ui) { vm in
        let content = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.text(id: id, content: content, isHeader: true))
            return id
        }
        try vm.push(id)
    }

    vm.define("BUTTON", doc: "( label action -- id ) Add a button running shmorth code on tap", in: ui) { vm in
        let action = try vm.popString()
        let label = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.button(id: id, label: label, action: action))
            return id
        }
        try vm.push(id)
    }

    vm.define("TOGGLE", doc: "( label flag -- id ) Add a toggle switch", in: ui) { vm in
        let flag = try vm.pop() != 0
        let label = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.toggle(id: id, label: label, isOn: flag, action: nil))
            return id
        }
        try vm.push(id)
    }

    vm.define("TOGGLE-ACTION", doc: "( id action -- ) Run shmorth code when toggle changes", in: ui) { vm in
        let action = try vm.popString()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.setToggleAction(id: id, action: action) }
    }

    vm.define("SLIDER", doc: "( label fmin fmax fval -- id ) Add a floating-point slider", in: ui) { vm in
        let value = try vm.popReal()
        let maxVal = try vm.popReal()
        let minVal = try vm.popReal()
        let label = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.slider(id: id, label: label, value: value, min: minVal, max: maxVal, action: nil))
            return id
        }
        try vm.push(id)
    }

    vm.define("SLIDER-ACTION", doc: "( id action -- ) Run shmorth code when slider changes", in: ui) { vm in
        let action = try vm.popString()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.setSliderAction(id: id, action: action) }
    }

    vm.define("FIELD", doc: "( placeholder -- id ) Add a text input field", in: ui) { vm in
        let placeholder = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.field(id: id, placeholder: placeholder, text: "", action: nil))
            return id
        }
        try vm.push(id)
    }

    vm.define("FIELD-ACTION", doc: "( id action -- ) Run shmorth code when field submits", in: ui) { vm in
        let action = try vm.popString()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.setFieldAction(id: id, action: action) }
    }

    vm.define("ICON", doc: "( sf-symbol -- id ) Add an SF Symbol image", in: ui) { vm in
        let name = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.icon(id: id, systemName: name))
            return id
        }
        try vm.push(id)
    }

    vm.define("SET-TEXT", doc: "( id cstr -- ) Update text or label for a node", in: ui) { vm in
        let value = try vm.popString()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.setText(id: id, value) }
    }

    vm.define("GET-TEXT", doc: "( id -- cstr ) Get text or label of a node", in: ui) { vm in
        let id = try vm.pop()
        let value = MainActor.assumeIsolated { store.getText(id: id) }
        try vm.push(string: value)
    }

    vm.define("GET-FLAG", doc: "( id -- flag ) Get toggle boolean state (-1 or 0)", in: ui) { vm in
        let id = try vm.pop()
        let isOn = MainActor.assumeIsolated { store.getFlag(id: id) }
        try vm.push(isOn ? -1 : 0)
    }

    vm.define("GET-VAL", doc: "( id -- fval ) Get slider floating-point value", in: ui) { vm in
        let id = try vm.pop()
        let val = MainActor.assumeIsolated { store.getSliderValue(id: id) }
        try vm.push(real: val)
    }

    vm.define("VSTACK", doc: "( -- ) Begin a vertical layout container", in: ui) { _ in
        MainActor.assumeIsolated { store.beginVStack() }
    }

    vm.define("HSTACK", doc: "( -- ) Begin a horizontal layout container", in: ui) { _ in
        MainActor.assumeIsolated { store.beginHStack() }
    }

    vm.define("END", doc: "( -- ) Close current VSTACK or HSTACK container", in: ui) { _ in
        MainActor.assumeIsolated { store.endContainer() }
    }

    vm.define("SPACER", doc: "( -- ) Add a flexible spacer", in: ui) { _ in
        MainActor.assumeIsolated { store.append(.spacer(id: store.allocateID())) }
    }

    vm.define("DIVIDER", doc: "( -- ) Add a horizontal divider", in: ui) { _ in
        MainActor.assumeIsolated { store.append(.divider(id: store.allocateID())) }
    }

    _ = runAction
}

struct ShmorthCanvasSheet: View {
    @ObservedObject var store: ShmorthUIStore
    var isStandalone: Bool = false
    var onExitStandalone: (() -> Void)? = nil
    var onAction: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Group {
                if store.roots.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "rectangle.on.rectangle.angled")
                            .font(.largeTitle)
                            .foregroundColor(.secondary)
                        Text("Canvas is empty")
                            .font(.headline)
                            .foregroundColor(.secondary)
                        Text("Use ALSO STRING ALSO UI and words like\nHEADER, TEXT, BUTTON, TOGGLE, SLIDER, SHOW.")
                            .font(.system(.caption, design: .monospaced))
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 14) {
                            ForEach(store.roots) { node in
                                NodeView(node: node, store: store, onAction: onAction)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                    }
                }
            }
            .navigationTitle(store.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if isStandalone {
                        Button {
                            onExitStandalone?()
                        } label: {
                            Label("IDE", systemImage: "terminal")
                        }
                    } else {
                        Button("Close") {
                            dismiss()
                        }
                    }
                }
                if !store.roots.isEmpty && !isStandalone {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Clear") {
                            store.clear()
                        }
                    }
                }
            }
        }
    }
}

private struct NodeView: View {
    let node: ShmorthUINode
    @ObservedObject var store: ShmorthUIStore
    var onAction: (String) -> Void

    var body: some View {
        switch node {
        case .text(_, let content, let isHeader):
            Text(content)
                .font(isHeader ? .title2.weight(.bold) : .body)
                .frame(maxWidth: .infinity, alignment: .leading)

        case .button(_, let label, let action):
            Button(label) {
                onAction(action)
            }
            .buttonStyle(.borderedProminent)

        case .toggle(let id, let label, let isOn, let action):
            Toggle(label, isOn: Binding(
                get: { isOn },
                set: { newValue in
                    store.setToggle(id: id, isOn: newValue)
                    if let action, !action.isEmpty {
                        onAction(action)
                    }
                }
            ))

        case .slider(let id, let label, let value, let minVal, let maxVal, let action):
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(label)
                    Spacer()
                    Text(String(format: "%.2f", value))
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(.secondary)
                }
                Slider(
                    value: Binding(
                        get: { value },
                        set: { newValue in
                            store.setSlider(id: id, value: newValue)
                            if let action, !action.isEmpty {
                                onAction(action)
                            }
                        }
                    ),
                    in: minVal...max(minVal + 0.0001, maxVal)
                )
            }

        case .field(let id, let placeholder, let text, let action):
            TextField(placeholder, text: Binding(
                get: { text },
                set: { store.setFieldText(id: id, text: $0) }
            ))
            .textFieldStyle(.roundedBorder)
            .onSubmit {
                if let action, !action.isEmpty {
                    onAction(action)
                }
            }

        case .icon(_, let systemName):
            Image(systemName: systemName)
                .font(.title2)
                .foregroundColor(.accentColor)

        case .spacer:
            Spacer(minLength: 8)

        case .divider:
            Divider()

        case .vstack(_, let children):
            VStack(alignment: .leading, spacing: 10) {
                ForEach(children) { child in
                    NodeView(node: child, store: store, onAction: onAction)
                }
            }

        case .hstack(_, let children):
            HStack(alignment: .center, spacing: 10) {
                ForEach(children) { child in
                    NodeView(node: child, store: store, onAction: onAction)
                }
            }
        }
    }
}
