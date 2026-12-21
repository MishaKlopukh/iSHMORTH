import Foundation
import Shmorth
import SwiftUI

struct ShmorthNodeStyle {
    var foregroundColor: String?
    var backgroundColor: String?
    var padding: Double?
    var cornerRadius: Double?
    var opacity: Double?
    var width: Double?
    var height: Double?
    var fontName: String?
    var fontSize: Double?
    var isBold: Bool = false
    var isHidden: Bool = false
    var isDisabled: Bool = false
    var borderColor: String?
    var borderWidth: Double?
    var shadowColor: String?
    var shadowRadius: Double?
    var shadowX: Double = 0
    var shadowY: Double = 0
    var rotationDegrees: Double?
    var scale: Double?
    var offsetX: Double = 0
    var offsetY: Double = 0
    var tapActionXT: Int64?
}

enum ShmorthUINode: Identifiable {
    case text(id: Int64, content: String, isHeader: Bool)
    case button(id: Int64, label: String, actionXT: Int64)
    case toggle(id: Int64, label: String, isOn: Bool, actionXT: Int64?)
    case slider(id: Int64, label: String, value: Double, min: Double, max: Double, actionXT: Int64?)
    case field(id: Int64, placeholder: String, text: String, actionXT: Int64?)
    case secureField(id: Int64, placeholder: String, text: String, actionXT: Int64?)
    case textEditor(id: Int64, text: String)
    case stepper(id: Int64, label: String, value: Int64, min: Int64, max: Int64, actionXT: Int64?)
    case picker(id: Int64, label: String, options: [String], selectedIndex: Int, actionXT: Int64?)
    case datePicker(id: Int64, label: String, timestamp: Double, actionXT: Int64?)
    case progress(id: Int64, label: String, value: Double, total: Double, indeterminate: Bool)
    case gauge(id: Int64, label: String, value: Double, min: Double, max: Double)
    case colorPicker(id: Int64, label: String, hex: String, actionXT: Int64?)
    case imageURL(id: Int64, url: String)
    case link(id: Int64, label: String, url: String)
    case label(id: Int64, title: String, systemName: String)
    case icon(id: Int64, systemName: String)
    case shape(id: Int64, kind: String, width: Double, height: Double, color: String)
    case spacer(id: Int64)
    case divider(id: Int64)
    case vstack(id: Int64, children: [ShmorthUINode])
    case hstack(id: Int64, children: [ShmorthUINode])
    case zstack(id: Int64, children: [ShmorthUINode])
    case scroll(id: Int64, children: [ShmorthUINode])
    case hscroll(id: Int64, children: [ShmorthUINode])
    case form(id: Int64, children: [ShmorthUINode])
    case list(id: Int64, children: [ShmorthUINode])
    case tabView(id: Int64, children: [ShmorthUINode])
    case menu(id: Int64, title: String, children: [ShmorthUINode])
    case navLink(id: Int64, title: String, children: [ShmorthUINode])
    case section(id: Int64, title: String, children: [ShmorthUINode])
    case disclosure(id: Int64, title: String, isExpanded: Bool, children: [ShmorthUINode])

    var id: Int64 {
        switch self {
        case .text(let id, _, _),
            .button(let id, _, _),
            .toggle(let id, _, _, _),
            .slider(let id, _, _, _, _, _),
            .field(let id, _, _, _),
            .secureField(let id, _, _, _),
            .textEditor(let id, _),
            .stepper(let id, _, _, _, _, _),
            .picker(let id, _, _, _, _),
            .datePicker(let id, _, _, _),
            .progress(let id, _, _, _, _),
            .gauge(let id, _, _, _, _),
            .colorPicker(let id, _, _, _),
            .imageURL(let id, _),
            .link(let id, _, _),
            .label(let id, _, _),
            .icon(let id, _),
            .shape(let id, _, _, _, _),
            .spacer(let id),
            .divider(let id),
            .vstack(let id, _),
            .hstack(let id, _),
            .zstack(let id, _),
            .scroll(let id, _),
            .hscroll(let id, _),
            .form(let id, _),
            .list(let id, _),
            .tabView(let id, _),
            .menu(let id, _, _),
            .navLink(let id, _, _),
            .section(let id, _, _),
            .disclosure(let id, _, _, _):
            return id
        }
    }
}

@MainActor
final class ShmorthUIStore: ObservableObject {
    @Published var title: String = "Canvas"
    @Published var isPresented: Bool = false
    @Published var alertTitle: String?
    @Published var alertMessage: String = ""
    @Published var styles: [Int64: ShmorthNodeStyle] = [:]
    @Published private(set) var roots: [ShmorthUINode] = []

    private enum ContainerKind {
        case vstack
        case hstack
        case zstack
        case scroll
        case hscroll
        case form
        case list
        case tabView
        case menu(String)
        case navLink(String)
        case section(String)
        case disclosure(String, Bool)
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
        styles.removeAll()
        alertTitle = nil
        alertMessage = ""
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

    func beginZStack() {
        containerStack.append((id: allocateID(), kind: .zstack, children: []))
    }

    func beginScroll() {
        containerStack.append((id: allocateID(), kind: .scroll, children: []))
    }

    func beginHScroll() {
        containerStack.append((id: allocateID(), kind: .hscroll, children: []))
    }

    func beginForm() {
        containerStack.append((id: allocateID(), kind: .form, children: []))
    }

    func beginList() {
        containerStack.append((id: allocateID(), kind: .list, children: []))
    }

    func beginTabView() {
        containerStack.append((id: allocateID(), kind: .tabView, children: []))
    }

    func beginMenu(title: String) {
        containerStack.append((id: allocateID(), kind: .menu(title), children: []))
    }

    func beginNavLink(title: String) {
        containerStack.append((id: allocateID(), kind: .navLink(title), children: []))
    }

    func setColorHex(id: Int64, hex: String) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .colorPicker(let id, let label, _, let actionXT) = node {
                node = .colorPicker(id: id, label: label, hex: hex, actionXT: actionXT)
            }
        }
    }

    func getColorHex(id: Int64) -> String {
        guard case .colorPicker(_, _, let hex, _) = findNode(id: id, in: roots) else { return "#000000" }
        return hex
    }

    func beginSection(title: String) {
        containerStack.append((id: allocateID(), kind: .section(title), children: []))
    }

    func beginDisclosure(title: String, isExpanded: Bool = false) {
        containerStack.append(
            (id: allocateID(), kind: .disclosure(title, isExpanded), children: []))
    }

    func endContainer() {
        guard let frame = containerStack.popLast() else { return }
        let node: ShmorthUINode
        switch frame.kind {
        case .vstack:
            node = .vstack(id: frame.id, children: frame.children)
        case .hstack:
            node = .hstack(id: frame.id, children: frame.children)
        case .zstack:
            node = .zstack(id: frame.id, children: frame.children)
        case .scroll:
            node = .scroll(id: frame.id, children: frame.children)
        case .hscroll:
            node = .hscroll(id: frame.id, children: frame.children)
        case .form:
            node = .form(id: frame.id, children: frame.children)
        case .list:
            node = .list(id: frame.id, children: frame.children)
        case .tabView:
            node = .tabView(id: frame.id, children: frame.children)
        case .menu(let title):
            node = .menu(id: frame.id, title: title, children: frame.children)
        case .navLink(let title):
            node = .navLink(id: frame.id, title: title, children: frame.children)
        case .section(let title):
            node = .section(id: frame.id, title: title, children: frame.children)
        case .disclosure(let title, let isExpanded):
            node = .disclosure(
                id: frame.id, title: title, isExpanded: isExpanded, children: frame.children)
        }
        append(node)
    }

    func updateStyle(id: Int64, _ mutate: (inout ShmorthNodeStyle) -> Void) {
        var style = styles[id] ?? ShmorthNodeStyle()
        mutate(&style)
        styles[id] = style
    }

    func setStepperValue(id: Int64, value: Int64) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .stepper(let id, let label, _, let minVal, let maxVal, let actionXT) = node {
                node = .stepper(
                    id: id, label: label, value: value, min: minVal, max: maxVal, actionXT: actionXT)
            }
        }
    }

    func getStepperValue(id: Int64) -> Int64 {
        guard case .stepper(_, _, let value, _, _, _) = findNode(id: id, in: roots) else {
            return 0
        }
        return value
    }

    func setPickerIndex(id: Int64, index: Int) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .picker(let id, let label, let options, _, let actionXT) = node {
                node = .picker(
                    id: id, label: label, options: options, selectedIndex: index, actionXT: actionXT)
            }
        }
    }

    func getPickerIndex(id: Int64) -> Int64 {
        guard case .picker(_, _, _, let idx, _) = findNode(id: id, in: roots) else { return 0 }
        return Int64(idx)
    }

    func setDatePicker(id: Int64, timestamp: Double) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .datePicker(let id, let label, _, let actionXT) = node {
                node = .datePicker(id: id, label: label, timestamp: timestamp, actionXT: actionXT)
            }
        }
    }

    func setProgress(id: Int64, value: Double) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .progress(let id, let label, _, let total, let indeterminate) = node {
                node = .progress(
                    id: id, label: label, value: value, total: total, indeterminate: indeterminate)
            }
        }
    }

    func getProgress(id: Int64) -> Double {
        guard case .progress(_, _, let value, _, _) = findNode(id: id, in: roots) else { return 0 }
        return value
    }

    func getDatePicker(id: Int64) -> Double {
        guard case .datePicker(_, _, let timestamp, _) = findNode(id: id, in: roots) else { return 0 }
        return timestamp
    }

    func getInt(id: Int64) -> Int64 {
        guard let node = findNode(id: id, in: roots) else { return 0 }
        switch node {
        case .picker(_, _, _, let idx, _): return Int64(idx)
        case .stepper(_, _, let val, _, _, _): return val
        default: return 0
        }
    }

    func setInt(id: Int64, value: Int64) {
        _ = updateNode(id: id, in: &roots) { node in
            switch node {
            case .picker(let id, let label, let options, _, let actionXT):
                node = .picker(id: id, label: label, options: options, selectedIndex: max(0, min(options.count - 1, Int(value))), actionXT: actionXT)
            case .stepper(let id, let label, _, let minVal, let maxVal, let actionXT):
                node = .stepper(id: id, label: label, value: max(minVal, min(maxVal, value)), min: minVal, max: maxVal, actionXT: actionXT)
            default:
                break
            }
        }
    }

    func removeNode(id: Int64) {
        func strip(from list: inout [ShmorthUINode]) {
            list.removeAll { $0.id == id }
            for i in list.indices {
                switch list[i] {
                case .vstack(let cid, var c): strip(from: &c); list[i] = .vstack(id: cid, children: c)
                case .hstack(let cid, var c): strip(from: &c); list[i] = .hstack(id: cid, children: c)
                case .zstack(let cid, var c): strip(from: &c); list[i] = .zstack(id: cid, children: c)
                case .scroll(let cid, var c): strip(from: &c); list[i] = .scroll(id: cid, children: c)
                case .hscroll(let cid, var c): strip(from: &c); list[i] = .hscroll(id: cid, children: c)
                case .form(let cid, var c): strip(from: &c); list[i] = .form(id: cid, children: c)
                case .list(let cid, var c): strip(from: &c); list[i] = .list(id: cid, children: c)
                case .tabView(let cid, var c): strip(from: &c); list[i] = .tabView(id: cid, children: c)
                case .menu(let cid, let t, var c): strip(from: &c); list[i] = .menu(id: cid, title: t, children: c)
                case .navLink(let cid, let t, var c): strip(from: &c); list[i] = .navLink(id: cid, title: t, children: c)
                case .section(let cid, let t, var c): strip(from: &c); list[i] = .section(id: cid, title: t, children: c)
                case .disclosure(let cid, let t, let e, var c): strip(from: &c); list[i] = .disclosure(id: cid, title: t, isExpanded: e, children: c)
                default: break
                }
            }
        }
        strip(from: &roots)
        styles.removeValue(forKey: id)
    }

    func setDisclosureExpanded(id: Int64, isExpanded: Bool) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .disclosure(let id, let title, _, let children) = node {
                node = .disclosure(id: id, title: title, isExpanded: isExpanded, children: children)
            }
        }
    }

    // MARK: - Lookup & Mutation

    private func updateNode(
        id: Int64, in list: inout [ShmorthUINode], transform: (inout ShmorthUINode) -> Void
    ) -> Bool {
        for index in list.indices {
            if list[index].id == id {
                transform(&list[index])
                return true
            }
            switch list[index] {
            case .vstack(let cid, var children):
                if updateNode(id: id, in: &children, transform: transform) {
                    list[index] = .vstack(id: cid, children: children); return true
                }
            case .hstack(let cid, var children):
                if updateNode(id: id, in: &children, transform: transform) {
                    list[index] = .hstack(id: cid, children: children); return true
                }
            case .zstack(let cid, var children):
                if updateNode(id: id, in: &children, transform: transform) {
                    list[index] = .zstack(id: cid, children: children); return true
                }
            case .scroll(let cid, var children):
                if updateNode(id: id, in: &children, transform: transform) {
                    list[index] = .scroll(id: cid, children: children); return true
                }
            case .hscroll(let cid, var children):
                if updateNode(id: id, in: &children, transform: transform) {
                    list[index] = .hscroll(id: cid, children: children); return true
                }
            case .form(let cid, var children):
                if updateNode(id: id, in: &children, transform: transform) {
                    list[index] = .form(id: cid, children: children); return true
                }
            case .list(let cid, var children):
                if updateNode(id: id, in: &children, transform: transform) {
                    list[index] = .list(id: cid, children: children); return true
                }
            case .tabView(let cid, var children):
                if updateNode(id: id, in: &children, transform: transform) {
                    list[index] = .tabView(id: cid, children: children); return true
                }
            case .menu(let cid, let title, var children):
                if updateNode(id: id, in: &children, transform: transform) {
                    list[index] = .menu(id: cid, title: title, children: children); return true
                }
            case .navLink(let cid, let title, var children):
                if updateNode(id: id, in: &children, transform: transform) {
                    list[index] = .navLink(id: cid, title: title, children: children); return true
                }
            case .section(let cid, let title, var children):
                if updateNode(id: id, in: &children, transform: transform) {
                    list[index] = .section(id: cid, title: title, children: children); return true
                }
            case .disclosure(let cid, let title, let expanded, var children):
                if updateNode(id: id, in: &children, transform: transform) {
                    list[index] = .disclosure(id: cid, title: title, isExpanded: expanded, children: children); return true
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
            case .vstack(_, let children),
                 .hstack(_, let children),
                 .zstack(_, let children),
                 .scroll(_, let children),
                 .hscroll(_, let children),
                 .form(_, let children),
                 .list(_, let children),
                 .tabView(_, let children),
                 .menu(_, _, let children),
                 .navLink(_, _, let children),
                 .section(_, _, let children),
                 .disclosure(_, _, _, let children):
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
            case .button(let id, _, let actionXT):
                node = .button(id: id, label: value, actionXT: actionXT)
            case .field(let id, let placeholder, _, let actionXT):
                node = .field(id: id, placeholder: placeholder, text: value, actionXT: actionXT)
            case .secureField(let id, let placeholder, _, let actionXT):
                node = .secureField(id: id, placeholder: placeholder, text: value, actionXT: actionXT)
            case .textEditor(let id, _):
                node = .textEditor(id: id, text: value)
            case .toggle(let id, _, let isOn, let actionXT):
                node = .toggle(id: id, label: value, isOn: isOn, actionXT: actionXT)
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
        case .secureField(_, _, let text, _): return text
        case .textEditor(_, let text): return text
        case .toggle(_, let label, _, _): return label
        case .slider(_, let label, _, _, _, _): return label
        default: return ""
        }
    }

    func setToggle(id: Int64, isOn: Bool) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .toggle(let id, let label, _, let actionXT) = node {
                node = .toggle(id: id, label: label, isOn: isOn, actionXT: actionXT)
            }
        }
    }

    func setToggleAction(id: Int64, actionXT: Int64?) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .toggle(let id, let label, let isOn, _) = node {
                node = .toggle(id: id, label: label, isOn: isOn, actionXT: actionXT)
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
            if case .slider(let id, let label, _, let minVal, let maxVal, let actionXT) = node {
                node = .slider(
                    id: id, label: label, value: value, min: minVal, max: maxVal, actionXT: actionXT)
            }
        }
    }

    func setSliderAction(id: Int64, actionXT: Int64?) {
        _ = updateNode(id: id, in: &roots) { node in
            if case .slider(let id, let label, let value, let minVal, let maxVal, _) = node {
                node = .slider(
                    id: id, label: label, value: value, min: minVal, max: maxVal, actionXT: actionXT)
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
            switch node {
            case .field(let id, let placeholder, _, let actionXT):
                node = .field(id: id, placeholder: placeholder, text: text, actionXT: actionXT)
            case .secureField(let id, let placeholder, _, let actionXT):
                node = .secureField(id: id, placeholder: placeholder, text: text, actionXT: actionXT)
            default:
                break
            }
        }
    }

    func setFieldAction(id: Int64, actionXT: Int64?) {
        _ = updateNode(id: id, in: &roots) { node in
            switch node {
            case .field(let id, let placeholder, let text, _):
                node = .field(id: id, placeholder: placeholder, text: text, actionXT: actionXT)
            case .secureField(let id, let placeholder, let text, _):
                node = .secureField(id: id, placeholder: placeholder, text: text, actionXT: actionXT)
            default:
                break
            }
        }
    }
}

@MainActor
func registerShmorthUIPrimitives(
    on vm: ShmorthVM,
    store: ShmorthUIStore,
    runAction: @escaping @MainActor (Int64) -> Void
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

    vm.define(
        "BUTTON", doc: "( label xt -- id ) Add a button executing xt on tap", in: ui
    ) { vm in
        let xt = try vm.pop()
        let label = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.button(id: id, label: label, actionXT: xt))
            return id
        }
        try vm.push(id)
    }

    vm.define("TOGGLE", doc: "( label flag -- id ) Add a toggle switch", in: ui) { vm in
        let flag = try vm.pop() != 0
        let label = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.toggle(id: id, label: label, isOn: flag, actionXT: nil))
            return id
        }
        try vm.push(id)
    }

    vm.define("TOGGLE-ACTION", doc: "( id xt -- ) Execute xt when toggle changes (0 to clear)", in: ui)
    { vm in
        let xt = try vm.pop()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.setToggleAction(id: id, actionXT: xt == 0 ? nil : xt) }
    }

    vm.define("SLIDER", doc: "( label fmin fmax fval -- id ) Add a floating-point slider", in: ui) {
        vm in
        let value = try vm.popReal()
        let maxVal = try vm.popReal()
        let minVal = try vm.popReal()
        let label = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(
                .slider(id: id, label: label, value: value, min: minVal, max: maxVal, actionXT: nil))
            return id
        }
        try vm.push(id)
    }

    vm.define("SLIDER-ACTION", doc: "( id xt -- ) Execute xt when slider changes (0 to clear)", in: ui)
    { vm in
        let xt = try vm.pop()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.setSliderAction(id: id, actionXT: xt == 0 ? nil : xt) }
    }

    vm.define("FIELD", doc: "( placeholder -- id ) Add a text input field", in: ui) { vm in
        let placeholder = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.field(id: id, placeholder: placeholder, text: "", actionXT: nil))
            return id
        }
        try vm.push(id)
    }

    vm.define("FIELD-ACTION", doc: "( id xt -- ) Execute xt when field submits (0 to clear)", in: ui) {
        vm in
        let xt = try vm.pop()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.setFieldAction(id: id, actionXT: xt == 0 ? nil : xt) }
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

    // MARK: - Additional Containers

    vm.define("ZSTACK", doc: "( -- ) Begin a layered ZStack container", in: ui) { _ in
        MainActor.assumeIsolated { store.beginZStack() }
    }

    vm.define("SCROLL", doc: "( -- ) Begin a vertical ScrollView container", in: ui) { _ in
        MainActor.assumeIsolated { store.beginScroll() }
    }

    vm.define("HSCROLL", doc: "( -- ) Begin a horizontal ScrollView container", in: ui) { _ in
        MainActor.assumeIsolated { store.beginHScroll() }
    }

    vm.define("FORM", doc: "( -- ) Begin a Form container", in: ui) { _ in
        MainActor.assumeIsolated { store.beginForm() }
    }

    vm.define("LIST", doc: "( -- ) Begin a List container", in: ui) { _ in
        MainActor.assumeIsolated { store.beginList() }
    }

    vm.define("TABVIEW", doc: "( -- ) Begin a TabView container", in: ui) { _ in
        MainActor.assumeIsolated { store.beginTabView() }
    }

    vm.define("MENU", doc: "( title -- ) Begin a dropdown Menu container", in: ui) { vm in
        let title = try vm.popString()
        MainActor.assumeIsolated { store.beginMenu(title: title) }
    }

    vm.define("NAV-LINK", doc: "( title -- ) Begin a NavigationLink pushing its children", in: ui) { vm in
        let title = try vm.popString()
        MainActor.assumeIsolated { store.beginNavLink(title: title) }
    }

    vm.define("COLOR-PICKER", doc: "( label hex xt -- id ) Add a ColorPicker (xt or 0)", in: ui) { vm in
        let xt = try vm.pop()
        let hex = try vm.popString()
        let label = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.colorPicker(id: id, label: label, hex: hex, actionXT: xt == 0 ? nil : xt))
            return id
        }
        try vm.push(id)
    }

    vm.define("GET-COLOR", doc: "( id -- hex ) Get ColorPicker hex string", in: ui) { vm in
        let id = try vm.pop()
        let hex = MainActor.assumeIsolated { store.getColorHex(id: id) }
        try vm.push(string: hex)
    }

    vm.define("GAUGE", doc: "( label fmin fmax fval -- id ) Add a Gauge meter", in: ui) { vm in
        let val = try vm.popReal()
        let maxVal = try vm.popReal()
        let minVal = try vm.popReal()
        let label = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.gauge(id: id, label: label, value: val, min: minVal, max: max(minVal + 0.0001, maxVal)))
            return id
        }
        try vm.push(id)
    }

    vm.define("IMAGE-URL", doc: "( url -- id ) Load a remote image via AsyncImage", in: ui) { vm in
        let url = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.imageURL(id: id, url: url))
            return id
        }
        try vm.push(id)
    }

    vm.define("SECTION", doc: "( title -- ) Begin a labeled Section container", in: ui) { vm in
        let title = try vm.popString()
        MainActor.assumeIsolated { store.beginSection(title: title) }
    }

    vm.define(
        "DISCLOSURE", doc: "( title flag -- ) Begin a collapsible DisclosureGroup container", in: ui
    ) { vm in
        let expanded = try vm.pop() != 0
        let title = try vm.popString()
        MainActor.assumeIsolated { store.beginDisclosure(title: title, isExpanded: expanded) }
    }

    // MARK: - Additional Controls

    vm.define("SECURE-FIELD", doc: "( placeholder -- id ) Add a password SecureField", in: ui) {
        vm in
        let placeholder = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.secureField(id: id, placeholder: placeholder, text: "", actionXT: nil))
            return id
        }
        try vm.push(id)
    }

    vm.define("TEXT-EDITOR", doc: "( initialText -- id ) Add a multi-line TextEditor", in: ui) {
        vm in
        let text = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.textEditor(id: id, text: text))
            return id
        }
        try vm.push(id)
    }

    vm.define("STEPPER", doc: "( label min max val xt -- id ) Add an integer Stepper (xt or 0)", in: ui) {
        vm in
        let xt = try vm.pop()
        let val = try vm.pop()
        let maxVal = try vm.pop()
        let minVal = try vm.pop()
        let label = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(
                .stepper(
                    id: id, label: label, value: val, min: minVal, max: maxVal,
                    actionXT: xt == 0 ? nil : xt))
            return id
        }
        try vm.push(id)
    }

    vm.define(
        "PICKER",
        doc: "( label csvOptions idx xt -- id ) Add a Picker with comma-separated options (xt or 0)",
        in: ui
    ) { vm in
        let xt = try vm.pop()
        let idx = Int(try vm.pop())
        let csv = try vm.popString()
        let label = try vm.popString()
        let options = csv.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(
                .picker(
                    id: id, label: label, options: options, selectedIndex: max(0, idx),
                    actionXT: xt == 0 ? nil : xt))
            return id
        }
        try vm.push(id)
    }

    vm.define("DATE-PICKER", doc: "( label xt -- id ) Add a DatePicker (xt or 0)", in: ui) { vm in
        let xt = try vm.pop()
        let label = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(
                .datePicker(
                    id: id, label: label, timestamp: Date().timeIntervalSince1970,
                    actionXT: xt == 0 ? nil : xt))
            return id
        }
        try vm.push(id)
    }

    vm.define("PROGRESS", doc: "( label fval ftotal -- id ) Add a ProgressView bar", in: ui) { vm in
        let total = try vm.popReal()
        let val = try vm.popReal()
        let label = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(
                .progress(
                    id: id, label: label, value: val, total: max(0.0001, total),
                    indeterminate: false))
            return id
        }
        try vm.push(id)
    }

    vm.define("SPINNER", doc: "( label -- id ) Add an indeterminate ProgressView spinner", in: ui) {
        vm in
        let label = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.progress(id: id, label: label, value: 0, total: 1, indeterminate: true))
            return id
        }
        try vm.push(id)
    }

    vm.define("SET-PROGRESS", doc: "( id fval -- ) Update a ProgressView value", in: ui) { vm in
        let val = try vm.popReal()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.setProgress(id: id, value: val) }
    }

    vm.define("LINK", doc: "( label url -- id ) Add a SwiftUI Link", in: ui) { vm in
        let url = try vm.popString()
        let label = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.link(id: id, label: label, url: url))
            return id
        }
        try vm.push(id)
    }

    vm.define("LABEL", doc: "( title sf-symbol -- id ) Add a SwiftUI Label with icon", in: ui) {
        vm in
        let symbol = try vm.popString()
        let title = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.label(id: id, title: title, systemName: symbol))
            return id
        }
        try vm.push(id)
    }

    vm.define(
        "SHAPE", doc: "( kind fw fh color -- id ) Add a shape (rect|round|circle|capsule|ellipse)",
        in: ui
    ) { vm in
        let color = try vm.popString()
        let h = try vm.popReal()
        let w = try vm.popReal()
        let kind = try vm.popString()
        let id = MainActor.assumeIsolated { () -> Int64 in
            let id = store.allocateID()
            store.append(.shape(id: id, kind: kind, width: w, height: h, color: color))
            return id
        }
        try vm.push(id)
    }

    // MARK: - Alerts

    vm.define("ALERT", doc: "( title message -- ) Show an alert on the canvas", in: ui) { vm in
        let message = try vm.popString()
        let title = try vm.popString()
        MainActor.assumeIsolated {
            store.alertTitle = title
            store.alertMessage = message
        }
    }

    // MARK: - State Getters / Setters

    vm.define("GET-INT", doc: "( id -- n ) Get stepper or picker selected index", in: ui) { vm in
        let id = try vm.pop()
        let val = MainActor.assumeIsolated { store.getInt(id: id) }
        try vm.push(val)
    }

    vm.define("SET-INT", doc: "( id n -- ) Set stepper value or picker selected index", in: ui) { vm in
        let val = try vm.pop()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.setInt(id: id, value: val) }
    }

    vm.define("GET-DATE", doc: "( id -- ftimestamp ) Get DatePicker Unix timestamp", in: ui) { vm in
        let id = try vm.pop()
        let ts = MainActor.assumeIsolated { store.getDatePicker(id: id) }
        try vm.push(real: ts)
    }

    vm.define("SET-DATE", doc: "( id ftimestamp -- ) Set DatePicker Unix timestamp", in: ui) { vm in
        let ts = try vm.popReal()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.setDatePicker(id: id, timestamp: ts) }
    }

    vm.define("GET-PROGRESS", doc: "( id -- fval ) Get ProgressView current value", in: ui) { vm in
        let id = try vm.pop()
        let val = MainActor.assumeIsolated { store.getProgress(id: id) }
        try vm.push(real: val)
    }

    vm.define("REMOVE-NODE", doc: "( id -- ) Remove a node and its style from the canvas", in: ui) { vm in
        let id = try vm.pop()
        MainActor.assumeIsolated { store.removeNode(id: id) }
    }

    vm.define("SET-FLAG", doc: "( id flag -- ) Set toggle state", in: ui) { vm in
        let flag = try vm.pop() != 0
        let id = try vm.pop()
        MainActor.assumeIsolated { store.setToggle(id: id, isOn: flag) }
    }

    vm.define("SET-VAL", doc: "( id fval -- ) Set slider value", in: ui) { vm in
        let val = try vm.popReal()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.setSlider(id: id, value: val) }
    }

    // MARK: - View Modifiers

    vm.define("SET-FG", doc: "( id color -- ) Set foreground color (name or #RRGGBB)", in: ui) {
        vm in
        let color = try vm.popString()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.updateStyle(id: id) { $0.foregroundColor = color } }
    }

    vm.define("SET-BG", doc: "( id color -- ) Set background color (name or #RRGGBB)", in: ui) {
        vm in
        let color = try vm.popString()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.updateStyle(id: id) { $0.backgroundColor = color } }
    }

    vm.define("SET-PAD", doc: "( id fpoints -- ) Set padding on a node", in: ui) { vm in
        let pad = try vm.popReal()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.updateStyle(id: id) { $0.padding = pad } }
    }

    vm.define("SET-RADIUS", doc: "( id fpoints -- ) Set corner radius on a node", in: ui) { vm in
        let radius = try vm.popReal()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.updateStyle(id: id) { $0.cornerRadius = radius } }
    }

    vm.define("SET-OPACITY", doc: "( id falpha -- ) Set opacity (0.0..1.0) on a node", in: ui) {
        vm in
        let opacity = try vm.popReal()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.updateStyle(id: id) { $0.opacity = opacity } }
    }

    vm.define("SET-FRAME", doc: "( id fw fh -- ) Set explicit frame width and height", in: ui) {
        vm in
        let h = try vm.popReal()
        let w = try vm.popReal()
        let id = try vm.pop()
        MainActor.assumeIsolated {
            store.updateStyle(id: id) {
                $0.width = w
                $0.height = h
            }
        }
    }

    vm.define("SET-FONT-SIZE", doc: "( id fsize -- ) Set font size on a node", in: ui) { vm in
        let size = try vm.popReal()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.updateStyle(id: id) { $0.fontSize = size } }
    }

    vm.define("SET-BOLD", doc: "( id flag -- ) Toggle bold text on a node", in: ui) { vm in
        let bold = try vm.pop() != 0
        let id = try vm.pop()
        MainActor.assumeIsolated { store.updateStyle(id: id) { $0.isBold = bold } }
    }

    vm.define("SET-HIDDEN", doc: "( id flag -- ) Hide (-1) or show (0) a node", in: ui) { vm in
        let hidden = try vm.pop() != 0
        let id = try vm.pop()
        MainActor.assumeIsolated { store.updateStyle(id: id) { $0.isHidden = hidden } }
    }

    vm.define("SET-DISABLED", doc: "( id flag -- ) Disable (-1) or enable (0) a node", in: ui) {
        vm in
        let disabled = try vm.pop() != 0
        let id = try vm.pop()
        MainActor.assumeIsolated { store.updateStyle(id: id) { $0.isDisabled = disabled } }
    }

    vm.define("SET-BORDER", doc: "( id color fwidth -- ) Add a border stroke to a node", in: ui) { vm in
        let width = try vm.popReal()
        let color = try vm.popString()
        let id = try vm.pop()
        MainActor.assumeIsolated {
            store.updateStyle(id: id) {
                $0.borderColor = color
                $0.borderWidth = width
            }
        }
    }

    vm.define("SET-SHADOW", doc: "( id color fradius fx fy -- ) Add a drop shadow to a node", in: ui) { vm in
        let y = try vm.popReal()
        let x = try vm.popReal()
        let radius = try vm.popReal()
        let color = try vm.popString()
        let id = try vm.pop()
        MainActor.assumeIsolated {
            store.updateStyle(id: id) {
                $0.shadowColor = color
                $0.shadowRadius = radius
                $0.shadowX = x
                $0.shadowY = y
            }
        }
    }

    vm.define("SET-ROTATE", doc: "( id fdegrees -- ) Rotate a node in degrees", in: ui) { vm in
        let deg = try vm.popReal()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.updateStyle(id: id) { $0.rotationDegrees = deg } }
    }

    vm.define("SET-SCALE", doc: "( id fscale -- ) Scale a node uniformly", in: ui) { vm in
        let scale = try vm.popReal()
        let id = try vm.pop()
        MainActor.assumeIsolated { store.updateStyle(id: id) { $0.scale = scale } }
    }

    vm.define("SET-OFFSET", doc: "( id fx fy -- ) Offset a node by x,y points", in: ui) { vm in
        let y = try vm.popReal()
        let x = try vm.popReal()
        let id = try vm.pop()
        MainActor.assumeIsolated {
            store.updateStyle(id: id) {
                $0.offsetX = x
                $0.offsetY = y
            }
        }
    }

    vm.define("TAP-ACTION", doc: "( id xt -- ) Execute xt when node is tapped (0 to clear)", in: ui) { vm in
        let xt = try vm.pop()
        let id = try vm.pop()
        MainActor.assumeIsolated {
            store.updateStyle(id: id) { $0.tapActionXT = xt == 0 ? nil : xt }
        }
    }

    _ = runAction
}

struct ShmorthCanvasSheet: View {
    @ObservedObject var store: ShmorthUIStore
    var isStandalone: Bool = false
    var onExitStandalone: (() -> Void)? = nil
    var onAction: (Int64) -> Void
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
                        Text(
                            "Use ALSO STRING ALSO UI and words like\nHEADER, TEXT, BUTTON, TOGGLE, SLIDER, SHOW."
                        )
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    }
                    .padding()
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 10) {
                            ForEach(store.roots) { node in
                                NodeView(node: node, store: store, onAction: onAction)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(12)
                    }
                }
            }
            .navigationTitle(store.title)
            .navigationBarTitleDisplayMode(.inline)
            .alert(
                store.alertTitle ?? "",
                isPresented: Binding(
                    get: { store.alertTitle != nil },
                    set: { if !$0 { store.alertTitle = nil } }
                )
            ) {
                Button("OK", role: .cancel) { store.alertTitle = nil }
            } message: {
                Text(store.alertMessage)
            }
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
    var onAction: (Int64) -> Void

    var body: some View {
        let style = store.styles[node.id]
        rawBody
            .modifier(ShmorthStyleModifier(style: style, onAction: onAction))
    }

    @ViewBuilder
    private var rawBody: some View {
        switch node {
        case .text(_, let content, let isHeader):
            Text(content)
                .font(isHeader ? .headline.weight(.bold) : .subheadline)
                .frame(maxWidth: .infinity, alignment: .leading)

        case .button(_, let label, let actionXT):
            Button {
                if actionXT != 0 {
                    onAction(actionXT)
                }
            } label: {
                Text(label)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.small)

        case .toggle(let id, let label, let isOn, let actionXT):
            Toggle(
                label,
                isOn: Binding(
                    get: { isOn },
                    set: { newValue in
                        store.setToggle(id: id, isOn: newValue)
                        if let actionXT, actionXT != 0 {
                            onAction(actionXT)
                        }
                    }
                )
            )
            .font(.subheadline)
            .controlSize(.small)

        case .slider(let id, let label, let value, let minVal, let maxVal, let actionXT):
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(label)
                        .font(.subheadline)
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
                            if let actionXT, actionXT != 0 {
                                onAction(actionXT)
                            }
                        }
                    ),
                    in: minVal...max(minVal + 0.0001, maxVal)
                )
                .controlSize(.small)
            }

        case .field(let id, let placeholder, let text, let actionXT):
            TextField(
                placeholder,
                text: Binding(
                    get: { text },
                    set: { store.setFieldText(id: id, text: $0) }
                )
            )
            .font(.subheadline)
            .textFieldStyle(.roundedBorder)
            .controlSize(.small)
            .onSubmit {
                if let actionXT, actionXT != 0 {
                    onAction(actionXT)
                }
            }

        case .icon(_, let systemName):
            Image(systemName: systemName)
                .font(.headline)
                .foregroundColor(.accentColor)

        case .spacer:
            Spacer(minLength: 6)

        case .divider:
            Divider()

        case .vstack(_, let children):
            VStack(alignment: .leading, spacing: 8) {
                ForEach(children) { child in
                    NodeView(node: child, store: store, onAction: onAction)
                }
            }

        case .hstack(_, let children):
            HStack(alignment: .center, spacing: 8) {
                ForEach(children) { child in
                    NodeView(node: child, store: store, onAction: onAction)
                }
            }

        case .zstack(_, let children):
            ZStack {
                ForEach(children) { child in
                    NodeView(node: child, store: store, onAction: onAction)
                }
            }

        case .scroll(_, let children):
            ScrollView {
                VStack(alignment: .leading, spacing: 10) {
                    ForEach(children) { child in
                        NodeView(node: child, store: store, onAction: onAction)
                    }
                }
            }

        case .hscroll(_, let children):
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .center, spacing: 10) {
                    ForEach(children) { child in
                        NodeView(node: child, store: store, onAction: onAction)
                    }
                }
            }

        case .form(_, let children):
            Form {
                ForEach(children) { child in
                    NodeView(node: child, store: store, onAction: onAction)
                }
            }
            .frame(minHeight: 220)

        case .list(_, let children):
            List {
                ForEach(children) { child in
                    NodeView(node: child, store: store, onAction: onAction)
                }
            }
            .listStyle(.insetGrouped)
            .frame(minHeight: 220)

        case .tabView(_, let children):
            TabView {
                ForEach(children.indices, id: \.self) { idx in
                    NodeView(node: children[idx], store: store, onAction: onAction)
                        .tabItem { Label("Tab \(idx + 1)", systemImage: "square.grid.2x2") }
                }
            }
            .frame(minHeight: 260)

        case .menu(_, let title, let children):
            Menu(title) {
                ForEach(children) { child in
                    NodeView(node: child, store: store, onAction: onAction)
                }
            }

        case .navLink(_, let title, let children):
            NavigationLink(title) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach(children) { child in
                            NodeView(node: child, store: store, onAction: onAction)
                        }
                    }
                    .padding()
                }
                .navigationTitle(title)
            }

        case .colorPicker(let id, let label, let hex, let actionXT):
            ColorPicker(
                label,
                selection: Binding(
                    get: { shmorthColor(named: hex) ?? .accentColor },
                    set: { newColor in
                        let newHex = shmorthHexString(from: newColor)
                        store.setColorHex(id: id, hex: newHex)
                        if let actionXT, actionXT != 0 { onAction(actionXT) }
                    }
                )
            )
            .font(.subheadline)

        case .gauge(_, let label, let value, let minVal, let maxVal):
            Gauge(value: value, in: minVal...max(minVal + 0.0001, maxVal)) {
                Text(label)
            }

        case .imageURL(_, let raw):
            if let url = URL(string: raw) {
                AsyncImage(url: url) { image in
                    image.resizable().scaledToFit()
                } placeholder: {
                    ProgressView()
                }
            } else {
                Text("Invalid image URL").foregroundColor(.secondary)
            }

        case .section(_, let title, let children):
            Section(title) {
                ForEach(children) { child in
                    NodeView(node: child, store: store, onAction: onAction)
                }
            }

        case .disclosure(let id, let title, let isExpanded, let children):
            DisclosureGroup(
                title,
                isExpanded: Binding(
                    get: { isExpanded },
                    set: { store.setDisclosureExpanded(id: id, isExpanded: $0) }
                )
            ) {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(children) { child in
                        NodeView(node: child, store: store, onAction: onAction)
                    }
                }
                .padding(.top, 4)
            }

        case .secureField(let id, let placeholder, let text, let actionXT):
            SecureField(
                placeholder,
                text: Binding(
                    get: { text },
                    set: { store.setFieldText(id: id, text: $0) }
                )
            )
            .font(.subheadline)
            .textFieldStyle(.roundedBorder)
            .controlSize(.small)
            .onSubmit {
                if let actionXT, actionXT != 0 { onAction(actionXT) }
            }

        case .textEditor(let id, let text):
            TextEditor(
                text: Binding(
                    get: { text },
                    set: { store.setText(id: id, $0) }
                )
            )
            .font(.subheadline)
            .frame(minHeight: 88)
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.secondary.opacity(0.3)))

        case .stepper(let id, let label, let value, let minVal, let maxVal, let actionXT):
            Stepper(
                "\(label): \(value)",
                value: Binding(
                    get: { value },
                    set: { newVal in
                        store.setStepperValue(id: id, value: newVal)
                        if let actionXT, actionXT != 0 { onAction(actionXT) }
                    }
                ),
                in: minVal...max(minVal, maxVal)
            )
            .font(.subheadline)
            .controlSize(.small)

        case .picker(let id, let label, let options, let selectedIndex, let actionXT):
            Picker(
                label,
                selection: Binding(
                    get: { selectedIndex },
                    set: { newIdx in
                        store.setPickerIndex(id: id, index: newIdx)
                        if let actionXT, actionXT != 0 { onAction(actionXT) }
                    }
                )
            ) {
                ForEach(options.indices, id: \.self) { idx in
                    Text(options[idx]).tag(idx)
                }
            }
            .font(.subheadline)
            .controlSize(.small)

        case .datePicker(let id, let label, let timestamp, let actionXT):
            DatePicker(
                label,
                selection: Binding(
                    get: { Date(timeIntervalSince1970: timestamp) },
                    set: { newDate in
                        store.setDatePicker(id: id, timestamp: newDate.timeIntervalSince1970)
                        if let actionXT, actionXT != 0 { onAction(actionXT) }
                    }
                )
            )
            .font(.subheadline)
            .controlSize(.small)

        case .progress(_, let label, let value, let total, let indeterminate):
            if indeterminate {
                ProgressView(label)
            } else {
                ProgressView(label, value: value, total: total)
            }

        case .link(_, let label, let urlString):
            if let url = URL(string: urlString) {
                Link(label, destination: url)
            } else {
                Text(label).foregroundColor(.secondary)
            }

        case .label(_, let title, let systemName):
            Label(title, systemImage: systemName)

        case .shape(_, let kind, let width, let height, let colorName):
            let color = shmorthColor(named: colorName) ?? .accentColor
            Group {
                switch kind.lowercased() {
                case "circle": Circle().fill(color)
                case "capsule": Capsule().fill(color)
                case "ellipse": Ellipse().fill(color)
                case "round", "rounded": RoundedRectangle(cornerRadius: 12).fill(color)
                default: Rectangle().fill(color)
                }
            }
            .frame(width: width > 0 ? width : nil, height: height > 0 ? height : nil)
        }
    }
}

private struct ShmorthStyleModifier: ViewModifier {
    let style: ShmorthNodeStyle?
    var onAction: (Int64) -> Void

    func body(content: Content) -> some View {
        if let style {
            content
                .font(
                    style.fontSize.map {
                        .system(size: $0, weight: style.isBold ? .bold : .regular)
                    }
                )
                .foregroundColor(style.foregroundColor.flatMap(shmorthColor(named:)))
                .padding(style.padding ?? 0)
                .frame(width: style.width.map { CGFloat($0) }, height: style.height.map { CGFloat($0) })
                .background(style.backgroundColor.flatMap(shmorthColor(named:)))
                .cornerRadius(style.cornerRadius ?? 0)
                .opacity(style.isHidden ? 0 : (style.opacity ?? 1))
                .disabled(style.isDisabled)
                .overlay {
                    if let bc = style.borderColor.flatMap(shmorthColor(named:)),
                       let bw = style.borderWidth, bw > 0 {
                        RoundedRectangle(cornerRadius: style.cornerRadius ?? 0)
                            .stroke(bc, lineWidth: bw)
                    }
                }
                .shadow(
                    color: style.shadowColor.flatMap(shmorthColor(named:)) ?? .clear,
                    radius: style.shadowRadius ?? 0,
                    x: style.shadowX,
                    y: style.shadowY
                )
                .rotationEffect(.degrees(style.rotationDegrees ?? 0))
                .scaleEffect(style.scale ?? 1)
                .offset(x: style.offsetX, y: style.offsetY)
                .onTapGesture {
                    if let actionXT = style.tapActionXT, actionXT != 0 {
                        onAction(actionXT)
                    }
                }
        } else {
            content
        }
    }
}

private func shmorthColor(named raw: String) -> Color? {
    let name = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    switch name {
    case "red": return .red
    case "green": return .green
    case "blue": return .blue
    case "yellow": return .yellow
    case "orange": return .orange
    case "purple": return .purple
    case "pink": return .pink
    case "teal": return .teal
    case "indigo": return .indigo
    case "mint": return .mint
    case "cyan": return .cyan
    case "brown": return .brown
    case "gray", "grey": return .gray
    case "black": return .black
    case "white": return .white
    case "clear": return .clear
    case "primary": return .primary
    case "secondary": return .secondary
    case "accent": return .accentColor
    default:
        let hex = name.hasPrefix("#") ? String(name.dropFirst()) : name
        guard hex.count == 6, let value = UInt64(hex, radix: 16) else { return nil }
        return Color(
            red: Double((value >> 16) & 0xFF) / 255.0,
            green: Double((value >> 8) & 0xFF) / 255.0,
            blue: Double(value & 0xFF) / 255.0
        )
    }
}

private func shmorthHexString(from color: Color) -> String {
    let uiColor = UIColor(color)
    var r: CGFloat = 0
    var g: CGFloat = 0
    var b: CGFloat = 0
    var a: CGFloat = 0
    guard uiColor.getRed(&r, green: &g, blue: &b, alpha: &a) else {
        return "#000000"
    }
    return String(
        format: "#%02X%02X%02X",
        Int((r * 255).rounded()),
        Int((g * 255).rounded()),
        Int((b * 255).rounded())
    )
}
