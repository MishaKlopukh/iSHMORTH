import SwiftUI
import UIKit

struct EditorCursorInfo: Equatable {
    var line: Int = 1
    var column: Int = 1
    var tokenPrefix: String = ""
    var tokenRange: NSRange = NSRange(location: 0, length: 0)
}

struct CompletionInsertion: Equatable {
    let id = UUID()
    let word: String
    let range: NSRange
}

struct EditorJumpRequest: Equatable {
    let id = UUID()
    let line: Int
}

struct ShmorthCodeEditor: UIViewRepresentable {
    @Binding var text: String
    var knownWords: Set<String>
    @Binding var cursorInfo: EditorCursorInfo
    @Binding var pendingInsertion: CompletionInsertion?
    var pendingJump: EditorJumpRequest? = nil
    var searchMatches: [NSRange] = []
    var activeSearchIndex: Int? = nil
    var onLookupDoc: ((String) -> Void)? = nil
    var onToggleFind: (() -> Void)? = nil
    var onRun: (() -> Void)? = nil
    var onCloseTab: (() -> Void)? = nil

    private let font = UIFont.monospacedSystemFont(
        ofSize: UIFont.preferredFont(forTextStyle: .callout).pointSize,
        weight: .regular
    )

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UITextView {
        let view = ShmorthTextView()
        view.font = font
        view.autocapitalizationType = .none
        view.autocorrectionType = .no
        view.spellCheckingType = .no
        view.smartQuotesType = .no
        view.smartDashesType = .no
        view.smartInsertDeleteType = .no
        view.backgroundColor = .clear
        view.alwaysBounceVertical = true
        view.keyboardDismissMode = .interactive
        view.textContainerInset = UIEdgeInsets(top: 12, left: 10, bottom: 12, right: 10)
        view.delegate = context.coordinator
        view.onToggleFind = onToggleFind
        view.onRun = onRun
        view.onCloseTab = onCloseTab

        view.text = text
        ShmorthHighlighter.apply(to: view.textStorage, knownWords: knownWords, font: font)
        return view
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        context.coordinator.parent = self
        if let stv = uiView as? ShmorthTextView {
            stv.onToggleFind = onToggleFind
            stv.onRun = onRun
            stv.onCloseTab = onCloseTab
        }

        let wordsChanged = context.coordinator.lastKnownWords != knownWords
        let textChanged = uiView.text != text

        if textChanged || wordsChanged {
            let savedSelection = uiView.selectedRange
            if textChanged {
                uiView.text = text
            }
            ShmorthHighlighter.apply(to: uiView.textStorage, knownWords: knownWords, font: font)
            context.coordinator.lastKnownWords = knownWords

            let maxLen = (uiView.text as NSString).length
            let clampedLoc = min(savedSelection.location, maxLen)
            let clampedLen = min(savedSelection.length, maxLen - clampedLoc)
            uiView.selectedRange = NSRange(location: clampedLoc, length: clampedLen)
            context.coordinator.updateCursorInfo(for: uiView)
        }

        let searchChanged =
            context.coordinator.lastSearchMatches != searchMatches ||
            context.coordinator.lastActiveSearchIndex != activeSearchIndex
        if textChanged || wordsChanged || searchChanged {
            let storage = uiView.textStorage
            let fullLen = storage.length
            storage.beginEditing()
            storage.removeAttribute(.backgroundColor, range: NSRange(location: 0, length: fullLen))
            for (idx, range) in searchMatches.enumerated() where NSMaxRange(range) <= fullLen {
                let isActive = idx == activeSearchIndex
                let color = isActive
                    ? UIColor.systemOrange.withAlphaComponent(0.55)
                    : UIColor.systemYellow.withAlphaComponent(0.28)
                storage.addAttribute(.backgroundColor, value: color, range: range)
            }
            storage.endEditing()

            if searchChanged,
               let activeIdx = activeSearchIndex,
               activeIdx >= 0, activeIdx < searchMatches.count {
                let range = searchMatches[activeIdx]
                if NSMaxRange(range) <= fullLen {
                    uiView.selectedRange = range
                    uiView.scrollRangeToVisible(range)
                }
            }
            context.coordinator.lastSearchMatches = searchMatches
            context.coordinator.lastActiveSearchIndex = activeSearchIndex
        }

        if let jump = pendingJump,
           context.coordinator.lastHandledJumpID != jump.id {
            context.coordinator.lastHandledJumpID = jump.id
            let nsText = uiView.text as NSString
            var currentLine = 1
            var lineStart = 0
            while currentLine < jump.line && lineStart < nsText.length {
                let nextRange = nsText.range(of: "\n", range: NSRange(location: lineStart, length: nsText.length - lineStart))
                if nextRange.location == NSNotFound { break }
                lineStart = NSMaxRange(nextRange)
                currentLine += 1
            }
            if lineStart <= nsText.length {
                let lineRange = nsText.lineRange(for: NSRange(location: lineStart, length: 0))
                uiView.selectedRange = lineRange
                uiView.scrollRangeToVisible(lineRange)
                uiView.becomeFirstResponder()
                context.coordinator.updateCursorInfo(for: uiView)
            }
        }

        if let insertion = pendingInsertion,
           context.coordinator.lastHandledInsertionID != insertion.id {
            context.coordinator.lastHandledInsertionID = insertion.id
            let nsText = uiView.text as NSString
            if insertion.range.location + insertion.range.length <= nsText.length {
                let replacement = insertion.word + " "
                let updated = nsText.replacingCharacters(in: insertion.range, with: replacement)
                uiView.text = updated
                ShmorthHighlighter.apply(to: uiView.textStorage, knownWords: knownWords, font: font)
                let newCursor = insertion.range.location + (replacement as NSString).length
                uiView.selectedRange = NSRange(location: newCursor, length: 0)
                text = updated
                context.coordinator.updateCursorInfo(for: uiView)
            }
            DispatchQueue.main.async {
                pendingInsertion = nil
            }
        }
    }

    final class Coordinator: NSObject, UITextViewDelegate {
        var parent: ShmorthCodeEditor
        var lastKnownWords: Set<String> = []
        var lastHandledInsertionID: UUID?
        var lastHandledJumpID: UUID?
        var lastSearchMatches: [NSRange] = []
        var lastActiveSearchIndex: Int? = nil

        init(_ parent: ShmorthCodeEditor) {
            self.parent = parent
        }

        func textViewDidChange(_ textView: UITextView) {
            let savedSelection = textView.selectedRange
            parent.text = textView.text ?? ""
            ShmorthHighlighter.apply(
                to: textView.textStorage,
                knownWords: parent.knownWords,
                font: parent.font
            )
            textView.selectedRange = savedSelection
            updateCursorInfo(for: textView)
        }

        func textViewDidChangeSelection(_ textView: UITextView) {
            updateCursorInfo(for: textView)
        }

        func textView(
            _ textView: UITextView,
            editMenuForTextIn range: NSRange,
            suggestedActions: [UIMenuElement]
        ) -> UIMenu? {
            let nsText = (textView.text ?? "") as NSString
            guard let token = extractWordToken(in: nsText, range: range), !token.isEmpty else {
                return UIMenu(children: suggestedActions)
            }

            let lookupCallback = parent.onLookupDoc
            let docAction = UIAction(
                title: "Shmorth Doc: \(token)",
                image: UIImage(systemName: "book")
            ) { _ in
                DispatchQueue.main.async {
                    lookupCallback?(token)
                }
            }
            return UIMenu(children: [docAction] + suggestedActions)
        }

        private func extractWordToken(in nsText: NSString, range: NSRange) -> String? {
            guard nsText.length > 0 else { return nil }
            if range.length > 0, range.location + range.length <= nsText.length {
                let rawSelection = nsText.substring(with: range)
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                if let first = rawSelection.split(whereSeparator: { $0.isWhitespace }).first {
                    return String(first)
                }
            }
            // Also support right-click / cursor menu without dragging a selection!
            var probe = min(range.location, nsText.length - 1)
            if isWhitespace(nsText.character(at: probe)) {
                if probe > 0 && !isWhitespace(nsText.character(at: probe - 1)) {
                    probe -= 1
                } else {
                    return nil
                }
            }
            var start = probe
            while start > 0 && !isWhitespace(nsText.character(at: start - 1)) {
                start -= 1
            }
            var end = probe
            while end < nsText.length && !isWhitespace(nsText.character(at: end)) {
                end += 1
            }
            guard end > start else { return nil }
            return nsText.substring(with: NSRange(location: start, length: end - start))
        }

        func updateCursorInfo(for textView: UITextView) {
            let nsText = (textView.text ?? "") as NSString
            let loc = min(textView.selectedRange.location, nsText.length)

            var line = 1
            var lastNewline = -1
            for i in 0..<loc where nsText.character(at: i) == 10 {
                line += 1
                lastNewline = i
            }
            let column = loc - lastNewline

            var tokStart = loc
            while tokStart > 0 && !isWhitespace(nsText.character(at: tokStart - 1)) {
                tokStart -= 1
            }

            let tokRange = NSRange(location: tokStart, length: loc - tokStart)
            let prefix = tokRange.length > 0 ? nsText.substring(with: tokRange) : ""

            let info = EditorCursorInfo(
                line: line,
                column: column,
                tokenPrefix: prefix,
                tokenRange: tokRange
            )
            if parent.cursorInfo != info {
                DispatchQueue.main.async {
                    self.parent.cursorInfo = info
                }
            }
        }

        private func isWhitespace(_ unit: unichar) -> Bool {
            unit == 32 || unit == 9 || unit == 10 || unit == 13
        }
    }
}

final class ShmorthTextView: UITextView {
    var onToggleFind: (() -> Void)?
    var onRun: (() -> Void)?
    var onCloseTab: (() -> Void)?

    override var keyCommands: [UIKeyCommand]? {
        var cmds = super.keyCommands ?? []
        let bindings: [(String, UIKeyModifierFlags, Selector, String)] = [
            ("z", .command, #selector(handleUndo), "Undo"),
            ("z", .control, #selector(handleUndo), "Undo"),
            ("z", [.command, .shift], #selector(handleRedo), "Redo"),
            ("z", [.control, .shift], #selector(handleRedo), "Redo"),
            ("y", .control, #selector(handleRedo), "Redo"),
            ("a", .control, #selector(handleSelectAll), "Select All"),
            ("c", .control, #selector(handleCopy), "Copy"),
            ("x", .control, #selector(handleCut), "Cut"),
            ("v", .control, #selector(handlePaste), "Paste"),
            ("d", .command, #selector(handleDuplicateLine), "Duplicate Line"),
            ("d", .control, #selector(handleDuplicateLine), "Duplicate Line"),
            ("/", .command, #selector(handleToggleComment), "Toggle Comment"),
            ("/", .control, #selector(handleToggleComment), "Toggle Comment"),
            ("f", .command, #selector(handleFind), "Find"),
            ("f", .control, #selector(handleFind), "Find"),
            ("r", .command, #selector(handleRun), "Run"),
            ("r", .control, #selector(handleRun), "Run"),
            ("w", .command, #selector(handleCloseTab), "Close Tab"),
            ("\t", [], #selector(handleIndent), "Indent"),
            ("\t", .shift, #selector(handleOutdent), "Outdent"),
        ]
        for (input, mods, action, title) in bindings {
            let cmd = UIKeyCommand(title: title, action: action, input: input, modifierFlags: mods)
            if #available(iOS 15.0, *) {
                cmd.wantsPriorityOverSystemBehavior = true
            }
            cmds.append(cmd)
        }
        return cmds
    }

    @objc private func handleUndo() {
        undoManager?.undo()
    }

    @objc private func handleRedo() {
        undoManager?.redo()
    }

    @objc private func handleSelectAll() {
        selectAll(nil)
    }

    @objc private func handleCopy() {
        copy(nil)
    }

    @objc private func handleCut() {
        cut(nil)
    }

    @objc private func handlePaste() {
        paste(nil)
    }

    @objc private func handleFind() {
        onToggleFind?()
    }

    @objc private func handleRun() {
        onRun?()
    }

    @objc private func handleCloseTab() {
        onCloseTab?()
    }

    @objc private func handleDuplicateLine() {
        let ns = text as NSString
        let lineRange = ns.lineRange(for: selectedRange)
        let lineText = ns.substring(with: lineRange)
        let insertText = lineText.hasSuffix("\n") ? lineText : "\n" + lineText
        let insertPos = NSMaxRange(lineRange)
        if let start = position(from: beginningOfDocument, offset: insertPos),
           let range = textRange(from: start, to: start) {
            replace(range, withText: insertText)
        }
    }

    @objc private func handleToggleComment() {
        let ns = text as NSString
        let lineRange = ns.lineRange(for: selectedRange)
        let original = ns.substring(with: lineRange)
        let lines = original.components(separatedBy: "\n")
        let allCommented = lines.filter { !$0.isEmpty }.allSatisfy {
            $0.trimmingCharacters(in: .whitespaces).hasPrefix("\\")
        }
        let updated = lines.map { line -> String in
            guard !line.isEmpty else { return line }
            if allCommented {
                if let range = line.range(of: "\\ ") {
                    return line.replacingCharacters(in: range, with: "")
                } else if let range = line.range(of: "\\") {
                    return line.replacingCharacters(in: range, with: "")
                }
                return line
            } else {
                return "\\ " + line
            }
        }.joined(separator: "\n")

        if let start = position(from: beginningOfDocument, offset: lineRange.location),
           let end = position(from: beginningOfDocument, offset: NSMaxRange(lineRange)),
           let range = textRange(from: start, to: end) {
            replace(range, withText: updated)
        }
    }

    @objc private func handleIndent() {
        let ns = text as NSString
        if selectedRange.length == 0 {
            insertText("    ")
            return
        }
        let lineRange = ns.lineRange(for: selectedRange)
        let original = ns.substring(with: lineRange)
        let updated = original
            .components(separatedBy: "\n")
            .map { $0.isEmpty ? $0 : "    " + $0 }
            .joined(separator: "\n")
        if let start = position(from: beginningOfDocument, offset: lineRange.location),
           let end = position(from: beginningOfDocument, offset: NSMaxRange(lineRange)),
           let range = textRange(from: start, to: end) {
            replace(range, withText: updated)
        }
    }

    @objc private func handleOutdent() {
        let ns = text as NSString
        let lineRange = ns.lineRange(for: selectedRange)
        let original = ns.substring(with: lineRange)
        let updated = original
            .components(separatedBy: "\n")
            .map { line -> String in
                if line.hasPrefix("    ") { return String(line.dropFirst(4)) }
                if line.hasPrefix("\t") { return String(line.dropFirst(1)) }
                return line
            }
            .joined(separator: "\n")
        if let start = position(from: beginningOfDocument, offset: lineRange.location),
           let end = position(from: beginningOfDocument, offset: NSMaxRange(lineRange)),
           let range = textRange(from: start, to: end) {
            replace(range, withText: updated)
        }
    }
}
