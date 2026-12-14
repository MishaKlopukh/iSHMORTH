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

struct ShmorthCodeEditor: UIViewRepresentable {
    @Binding var text: String
    var knownWords: Set<String>
    @Binding var cursorInfo: EditorCursorInfo
    @Binding var pendingInsertion: CompletionInsertion?
    var onLookupDoc: ((String) -> Void)? = nil

    private let font = UIFont.monospacedSystemFont(
        ofSize: UIFont.preferredFont(forTextStyle: .callout).pointSize,
        weight: .regular
    )

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UITextView {
        let view = UITextView()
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

        view.text = text
        ShmorthHighlighter.apply(to: view.textStorage, knownWords: knownWords, font: font)
        return view
    }

    func updateUIView(_ uiView: UITextView, context: Context) {
        context.coordinator.parent = self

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
            guard range.length > 0 else {
                return UIMenu(children: suggestedActions)
            }
            let nsText = (textView.text ?? "") as NSString
            guard range.location + range.length <= nsText.length else {
                return UIMenu(children: suggestedActions)
            }
            let rawSelection = nsText.substring(with: range)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            guard let token = rawSelection.split(whereSeparator: { $0.isWhitespace }).first.map(String.init),
                  !token.isEmpty else {
                return UIMenu(children: suggestedActions)
            }

            let docAction = UIAction(
                title: "Shmorth Doc",
                image: UIImage(systemName: "book")
            ) { [weak self, weak textView] _ in
                textView?.resignFirstResponder()
                DispatchQueue.main.async {
                    self?.parent.onLookupDoc?(token)
                }
            }
            return UIMenu(children: [docAction] + suggestedActions)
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
