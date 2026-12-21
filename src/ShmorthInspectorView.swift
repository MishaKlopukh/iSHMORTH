import SwiftUI

struct ShmorthInspectorSheet: View {
    @ObservedObject var session: ShmorthSession
    @Environment(\.dismiss) private var dismiss
    @State private var selectedTab: Int = 0

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                Picker("Inspector", selection: $selectedTab) {
                    Text("UI Tree").tag(0)
                    Text("OBJC Handles").tag(1)
                    Text("Runtime").tag(2)
                }
                .pickerStyle(.segmented)
                .padding()

                switch selectedTab {
                case 0:
                    uiTreeList
                case 1:
                    objcHandlesList
                default:
                    runtimeList
                }
            }
            .navigationTitle("Inspector")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }

    private var uiTreeList: some View {
        List {
            Section {
                if session.uiStore.roots.isEmpty {
                    Text("No UI nodes on canvas.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(flatten(nodes: session.uiStore.roots, depth: 0), id: \.id) { item in
                        HStack {
                            Text(String(repeating: "  ", count: item.depth) + item.summary)
                                .font(.system(.caption, design: .monospaced))
                            Spacer()
                            Text("#\(item.id)")
                                .font(.system(.caption2, design: .monospaced).weight(.semibold))
                                .foregroundColor(.accentColor)
                        }
                    }
                }
            } header: {
                Text("Live SwiftUI Node Hierarchy")
            } footer: {
                Text("Pass a node's integer #id to UI words like SET-TEXT, GET-TEXT, GET-VAL, SET-FG, SET-HIDDEN, or REMOVE-NODE.")
            }
        }
    }

    private var objcHandlesList: some View {
        let entries = session.objcStore.handleEntries
        return List {
            Section {
                if entries.isEmpty {
                    Text("No retained Objective-C handles.")
                        .foregroundColor(.secondary)
                } else {
                    ForEach(entries, id: \.handle) { entry in
                        VStack(alignment: .leading, spacing: 2) {
                            HStack {
                                Text(entry.className)
                                    .font(.system(.subheadline, design: .monospaced).weight(.semibold))
                                Spacer()
                                Text("#\(entry.handle)")
                                    .font(.system(.caption2, design: .monospaced).weight(.semibold))
                                    .foregroundColor(.accentColor)
                            }
                            Text(entry.desc)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .lineLimit(2)
                        }
                    }
                }
            } header: {
                Text("Retained Objective-C Objects (\(entries.count))")
            } footer: {
                Text("Objective-C objects returned by CLASS, STR->NS, or SEND* stay retained until freed with `handle RELEASE` or `OBJC CLEAR`.")
            }
        }
    }

    private var runtimeList: some View {
        List {
            Section {
                if session.stack.isEmpty {
                    Text("Data Stack is empty (<0>).")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(Array(session.stack.enumerated().reversed()), id: \.offset) { idx, val in
                        let isTOS = idx == session.stack.count - 1
                        VStack(alignment: .leading, spacing: 3) {
                            HStack {
                                Text(isTOS ? "[\(idx)] TOS" : "[\(idx)]")
                                    .font(.system(.caption2, design: .monospaced).weight(.bold))
                                    .foregroundColor(isTOS ? .accentColor : .secondary)
                                Spacer()
                                Text("Int64: \(val)")
                                    .font(.system(.caption, design: .monospaced).weight(.semibold))
                            }
                            HStack {
                                Text("Hex: 0x\(String(UInt64(bitPattern: val), radix: 16, uppercase: true))")
                                    .font(.system(.caption2, design: .monospaced))
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text("Float64: \(formatBitcastDouble(val))")
                                    .font(.system(.caption2, design: .monospaced))
                                    .foregroundColor(.secondary)
                            }
                        }
                        .padding(.vertical, 2)
                    }
                }
            } header: {
                Text("Multi-Format Data Stack (\(session.stack.count) Cells)")
            } footer: {
                Text("Every Shmorth cell is 64 bits and can hold a signed integer, memory pointer, or bit-cast IEEE-754 double.")
            }

            Section {
                LabeledContent("Definitions Target", value: session.currentVocabName)
                if !session.searchOrderNames.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Lookup Priority (#1 searched first)")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Text(
                            session.searchOrderNames.enumerated()
                                .map { "#\($0.offset + 1) \($0.element)" }
                                .joined(separator: " → ")
                        )
                        .font(.system(.caption, design: .monospaced))
                    }
                }
            } header: {
                Text("Vocabularies (ORDER)")
            }

            Section("VM & Bridge State") {
                LabeledContent("Stack Depth", value: "\(session.stack.count)")
                LabeledContent("Active Timers", value: "\(session.timerManager.count)")
                LabeledContent("Draw Commands", value: "\(session.drawStore.commands.count)")
                LabeledContent("OBJC Handles", value: "\(session.objcStore.count)")
                LabeledContent("Base", value: "\(session.base)")
                LabeledContent("Compiling", value: session.isCompiling ? "Yes" : "No")
                LabeledContent("Trace", value: session.trace ? "On" : "Off")
            }

            Section("Last Network Request") {
                LabeledContent("Status", value: "\(session.netManager.lastStatus)")
                if !session.netManager.lastError.isEmpty {
                    Text(session.netManager.lastError)
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }

            Section("SQLite") {
                LabeledContent("Last Changes", value: "\(session.sqliteManager.changes)")
                if !session.sqliteManager.lastError.isEmpty {
                    Text(session.sqliteManager.lastError)
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }

            Section("Quick Reset Actions") {
                Button("Clear UI Canvas") { session.uiStore.clear() }
                Button("Clear Drawing Canvas") { session.drawStore.clear() }
                Button("Release All OBJC Handles") { session.objcStore.clear() }
                Button("Cancel All Timers") { session.timerManager.cancelAll() }
            }
        }
    }

    private func formatBitcastDouble(_ val: Int64) -> String {
        let dbl = Double(bitPattern: UInt64(bitPattern: val))
        if dbl.isNaN { return "NaN" }
        if dbl == 0 { return "0.0" }
        let a = abs(dbl)
        return (a >= 1e-4 && a < 1e7) ? String(format: "%g", dbl) : String(format: "%.3e", dbl)
    }

    private struct FlatNode {
        let id: Int64
        let depth: Int
        let summary: String
    }

    private func flatten(nodes: [ShmorthUINode], depth: Int) -> [FlatNode] {
        var out: [FlatNode] = []
        for node in nodes {
            switch node {
            case .text(let id, let c, let h):
                out.append(FlatNode(id: id, depth: depth, summary: "\(h ? "HEADER" : "TEXT") \"\(c)\""))
            case .button(let id, let l, _):
                out.append(FlatNode(id: id, depth: depth, summary: "BUTTON \"\(l)\""))
            case .toggle(let id, let l, let on, _):
                out.append(FlatNode(id: id, depth: depth, summary: "TOGGLE \"\(l)\" (\(on))"))
            case .slider(let id, let l, let v, _, _, _):
                out.append(FlatNode(id: id, depth: depth, summary: "SLIDER \"\(l)\" (\(String(format: "%.2f", v)))"))
            case .field(let id, let p, let t, _):
                out.append(FlatNode(id: id, depth: depth, summary: "FIELD \"\(p)\" = \"\(t)\""))
            case .secureField(let id, let p, _, _):
                out.append(FlatNode(id: id, depth: depth, summary: "SECURE-FIELD \"\(p)\""))
            case .textEditor(let id, _):
                out.append(FlatNode(id: id, depth: depth, summary: "TEXT-EDITOR"))
            case .stepper(let id, let l, let v, _, _, _):
                out.append(FlatNode(id: id, depth: depth, summary: "STEPPER \"\(l)\" = \(v)"))
            case .picker(let id, let l, _, let idx, _):
                out.append(FlatNode(id: id, depth: depth, summary: "PICKER \"\(l)\" idx=\(idx)"))
            case .datePicker(let id, let l, _, _):
                out.append(FlatNode(id: id, depth: depth, summary: "DATE-PICKER \"\(l)\""))
            case .progress(let id, let l, let v, let total, let ind):
                out.append(FlatNode(id: id, depth: depth, summary: ind ? "SPINNER \"\(l)\"" : "PROGRESS \"\(l)\" \(v)/\(total)"))
            case .link(let id, let l, let u):
                out.append(FlatNode(id: id, depth: depth, summary: "LINK \"\(l)\" -> \(u)"))
            case .label(let id, let t, let s):
                out.append(FlatNode(id: id, depth: depth, summary: "LABEL \"\(t)\" (\(s))"))
            case .icon(let id, let s):
                out.append(FlatNode(id: id, depth: depth, summary: "ICON (\(s))"))
            case .shape(let id, let k, let w, let h, let c):
                out.append(FlatNode(id: id, depth: depth, summary: "SHAPE \(k) \(w)x\(h) \(c)"))
            case .spacer(let id):
                out.append(FlatNode(id: id, depth: depth, summary: "SPACER"))
            case .divider(let id):
                out.append(FlatNode(id: id, depth: depth, summary: "DIVIDER"))
            case .vstack(let id, let ch):
                out.append(FlatNode(id: id, depth: depth, summary: "VSTACK (\(ch.count))"))
                out.append(contentsOf: flatten(nodes: ch, depth: depth + 1))
            case .hstack(let id, let ch):
                out.append(FlatNode(id: id, depth: depth, summary: "HSTACK (\(ch.count))"))
                out.append(contentsOf: flatten(nodes: ch, depth: depth + 1))
            case .zstack(let id, let ch):
                out.append(FlatNode(id: id, depth: depth, summary: "ZSTACK (\(ch.count))"))
                out.append(contentsOf: flatten(nodes: ch, depth: depth + 1))
            case .scroll(let id, let ch):
                out.append(FlatNode(id: id, depth: depth, summary: "SCROLL (\(ch.count))"))
                out.append(contentsOf: flatten(nodes: ch, depth: depth + 1))
            case .hscroll(let id, let ch):
                out.append(FlatNode(id: id, depth: depth, summary: "HSCROLL (\(ch.count))"))
                out.append(contentsOf: flatten(nodes: ch, depth: depth + 1))
            case .form(let id, let ch):
                out.append(FlatNode(id: id, depth: depth, summary: "FORM (\(ch.count))"))
                out.append(contentsOf: flatten(nodes: ch, depth: depth + 1))
            case .list(let id, let ch):
                out.append(FlatNode(id: id, depth: depth, summary: "LIST (\(ch.count))"))
                out.append(contentsOf: flatten(nodes: ch, depth: depth + 1))
            case .tabView(let id, let ch):
                out.append(FlatNode(id: id, depth: depth, summary: "TABVIEW (\(ch.count))"))
                out.append(contentsOf: flatten(nodes: ch, depth: depth + 1))
            case .menu(let id, let t, let ch):
                out.append(FlatNode(id: id, depth: depth, summary: "MENU \"\(t)\" (\(ch.count))"))
                out.append(contentsOf: flatten(nodes: ch, depth: depth + 1))
            case .navLink(let id, let t, let ch):
                out.append(FlatNode(id: id, depth: depth, summary: "NAV-LINK \"\(t)\" (\(ch.count))"))
                out.append(contentsOf: flatten(nodes: ch, depth: depth + 1))
            case .colorPicker(let id, let l, let h, _):
                out.append(FlatNode(id: id, depth: depth, summary: "COLOR-PICKER \"\(l)\" \(h)"))
            case .gauge(let id, let l, let v, let lo, let hi):
                out.append(FlatNode(id: id, depth: depth, summary: "GAUGE \"\(l)\" \(v) [\(lo)..\(hi)]"))
            case .imageURL(let id, let u):
                out.append(FlatNode(id: id, depth: depth, summary: "IMAGE-URL \(u)"))
            case .section(let id, let t, let ch):
                out.append(FlatNode(id: id, depth: depth, summary: "SECTION \"\(t)\" (\(ch.count))"))
                out.append(contentsOf: flatten(nodes: ch, depth: depth + 1))
            case .disclosure(let id, let t, let e, let ch):
                out.append(FlatNode(id: id, depth: depth, summary: "DISCLOSURE \"\(t)\" (\(e ? "open" : "closed"))"))
                out.append(contentsOf: flatten(nodes: ch, depth: depth + 1))
            }
        }
        return out
    }
}
