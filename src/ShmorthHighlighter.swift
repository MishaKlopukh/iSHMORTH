import UIKit

enum ShmorthHighlighter {
    private static let keywords: Set<String> = [
        ":", ":NONAME", ";", "IF", "ELSE", "THEN", "BEGIN", "UNTIL", "WHILE", "REPEAT",
        "DO", "?DO", "LOOP", "+LOOP", "I", "J", "LEAVE", "EXIT", "RECURSE",
        "IMMEDIATE", "CREATE", "DOES>", "VARIABLE", "CONSTANT", "VOCABULARY",
        "DEFINITIONS", "ONLY", "ALSO", "PREVIOUS", "ABORT", "QUIT", "EVALUATE"
    ]

    private static let stringOpeners: Set<String> = [
        "S\"", ".\"", "ABORT\"", "DOC\""
    ]

    private static let commentColor = UIColor.secondaryLabel
    private static let stringColor = UIColor.systemGreen
    private static let keywordColor = UIColor.systemPurple
    private static let definitionNameColor = UIColor.systemPink
    private static let numberColor = UIColor.systemOrange
    private static let knownWordColor = UIColor.systemBlue
    private static let defaultColor = UIColor.label

    static func apply(
        to storage: NSTextStorage,
        knownWords: Set<String>,
        font: UIFont
    ) {
        let source = storage.string
        let nsSource = source as NSString
        let fullRange = NSRange(location: 0, length: nsSource.length)

        storage.beginEditing()
        storage.setAttributes(
            [
                .font: font,
                .foregroundColor: defaultColor
            ],
            range: fullRange
        )

        let length = nsSource.length
        var index = 0
        var expectingDefinitionName = false

        while index < length {
            let ch = nsSource.character(at: index)
            if isWhitespace(ch) {
                index += 1
                continue
            }

            let tokStart = index
            var tokEnd = index
            while tokEnd < length && !isWhitespace(nsSource.character(at: tokEnd)) {
                tokEnd += 1
            }

            let tokRange = NSRange(location: tokStart, length: tokEnd - tokStart)
            let token = nsSource.substring(with: tokRange)
            let upper = token.uppercased()

            if token == "\\" {
                var lineEnd = tokEnd
                while lineEnd < length && nsSource.character(at: lineEnd) != 10 { // '\n'
                    lineEnd += 1
                }
                let commentRange = NSRange(location: tokStart, length: lineEnd - tokStart)
                storage.addAttribute(.foregroundColor, value: commentColor, range: commentRange)
                index = lineEnd
                expectingDefinitionName = false
                continue
            }

            if token == "(" {
                var closeIdx = tokEnd
                while closeIdx < length && nsSource.character(at: closeIdx) != 41 { // ')'
                    closeIdx += 1
                }
                if closeIdx < length {
                    closeIdx += 1
                }
                let commentRange = NSRange(location: tokStart, length: closeIdx - tokStart)
                storage.addAttribute(.foregroundColor, value: commentColor, range: commentRange)
                index = closeIdx
                continue
            }

            if stringOpeners.contains(upper) {
                storage.addAttribute(.foregroundColor, value: keywordColor, range: tokRange)
                var strEnd = tokEnd
                if strEnd < length && nsSource.character(at: strEnd) == 32 { // ' '
                    strEnd += 1
                }
                while strEnd < length && nsSource.character(at: strEnd) != 34 { // '"'
                    strEnd += 1
                }
                if strEnd < length {
                    strEnd += 1
                }
                if strEnd > tokEnd {
                    let strRange = NSRange(location: tokEnd, length: strEnd - tokEnd)
                    storage.addAttribute(.foregroundColor, value: stringColor, range: strRange)
                }
                index = strEnd
                expectingDefinitionName = false
                continue
            }

            if expectingDefinitionName {
                let boldFont = UIFont.monospacedSystemFont(ofSize: font.pointSize, weight: .semibold)
                storage.addAttributes(
                    [
                        .foregroundColor: definitionNameColor,
                        .font: boldFont
                    ],
                    range: tokRange
                )
                expectingDefinitionName = false
                index = tokEnd
                continue
            }

            if upper == ":" {
                storage.addAttribute(.foregroundColor, value: keywordColor, range: tokRange)
                expectingDefinitionName = true
            } else if keywords.contains(upper) {
                let boldFont = UIFont.monospacedSystemFont(ofSize: font.pointSize, weight: .semibold)
                storage.addAttributes(
                    [
                        .foregroundColor: keywordColor,
                        .font: boldFont
                    ],
                    range: tokRange
                )
            } else if isNumber(token) {
                storage.addAttribute(.foregroundColor, value: numberColor, range: tokRange)
            } else if knownWords.contains(upper) {
                storage.addAttribute(.foregroundColor, value: knownWordColor, range: tokRange)
            }

            index = tokEnd
        }

        storage.endEditing()
    }

    private static func isWhitespace(_ unit: unichar) -> Bool {
        unit == 32 || unit == 9 || unit == 10 || unit == 13
    }

    private static func isNumber(_ token: String) -> Bool {
        if token.isEmpty { return false }
        let lower = token.lowercased()
        if lower.hasPrefix("0x") || lower.hasPrefix("-0x") {
            let hexPart = lower.hasPrefix("-") ? String(lower.dropFirst(3)) : String(lower.dropFirst(2))
            return !hexPart.isEmpty && hexPart.allSatisfy { $0.isHexDigit }
        }
        if Int64(token) != nil { return true }
        if Double(token) != nil { return true }
        return false
    }
}
