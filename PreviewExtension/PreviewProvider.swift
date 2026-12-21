import Foundation
import QuickLook
import UniformTypeIdentifiers

final class PreviewProvider: QLPreviewProvider, @unchecked Sendable {
    func providePreview(for request: QLFilePreviewRequest) async throws -> QLPreviewReply {
        let source = try String(contentsOf: request.fileURL, encoding: .utf8)
        let html = Self.renderHTML(source: source, filename: request.fileURL.lastPathComponent)
        let data = Data(html.utf8)

        return QLPreviewReply(
            dataOfContentType: .html,
            contentSize: CGSize(width: 720, height: 560)
        ) { replyToUpdate in
            replyToUpdate.stringEncoding = .utf8
            replyToUpdate.title = request.fileURL.lastPathComponent
            return data
        }
    }

    private static let keywords: Set<String> = [
        ":", ":NONAME", ";", "IF", "ELSE", "THEN", "BEGIN", "UNTIL", "WHILE", "REPEAT",
        "DO", "?DO", "LOOP", "+LOOP", "I", "J", "LEAVE", "EXIT", "RECURSE",
        "IMMEDIATE", "CREATE", "DOES>", "VARIABLE", "CONSTANT", "VOCABULARY",
        "DEFINITIONS", "ONLY", "ALSO", "PREVIOUS", "ABORT", "QUIT", "EVALUATE"
    ]

    private static let stringOpeners: Set<String> = [
        "S\"", ".\"", "ABORT\"", "DOC\""
    ]

    private static func renderHTML(source: String, filename: String) -> String {
        let lineCount = max(1, source.components(separatedBy: .newlines).count)
        let highlighted = highlightToHTML(source)

        return """
        <!doctype html>
        <html>
        <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <style>
          :root { color-scheme: light dark; }
          body {
            margin: 0;
            font-family: -apple-system, BlinkMacSystemFont, sans-serif;
            background: #ffffff;
            color: #1c1c1e;
          }
          header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 10px 16px;
            border-bottom: 1px solid rgba(128,128,128,0.22);
            background: rgba(128,128,128,0.08);
            font-size: 12px;
          }
          .name { font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-weight: 600; }
          .meta { color: #6e6e73; }
          pre {
            margin: 0;
            padding: 16px;
            font-family: ui-monospace, SFMono-Regular, Menlo, monospace;
            font-size: 13px;
            line-height: 1.5;
            white-space: pre-wrap;
            word-break: break-word;
          }
          .cm { color: #6e6e73; }
          .st { color: #248a3d; }
          .kw { color: #8944ab; font-weight: 600; }
          .df { color: #d70015; font-weight: 600; }
          .nm { color: #c93400; }
          @media (prefers-color-scheme: dark) {
            body { background: #1c1c1e; color: #f2f2f7; }
            .meta { color: #98989d; }
            .cm { color: #98989d; }
            .st { color: #30d158; }
            .kw { color: #bf5af2; }
            .df { color: #ff375f; }
            .nm { color: #ff9f0a; }
          }
        </style>
        </head>
        <body>
          <header>
            <span class="name">\(escapeHTML(filename))</span>
            <span class="meta">shmorth · \(lineCount) lines</span>
          </header>
          <pre>\(highlighted)</pre>
        </body>
        </html>
        """
    }

    private static func highlightToHTML(_ source: String) -> String {
        let ns = source as NSString
        let len = ns.length
        var i = 0
        var out = ""
        var expectingDef = false

        while i < len {
            let ch = ns.character(at: i)
            if isWhitespace(ch) {
                let start = i
                while i < len && isWhitespace(ns.character(at: i)) { i += 1 }
                out += escapeHTML(ns.substring(with: NSRange(location: start, length: i - start)))
                continue
            }

            let tokStart = i
            while i < len && !isWhitespace(ns.character(at: i)) { i += 1 }
            let tokEnd = i
            let token = ns.substring(with: NSRange(location: tokStart, length: tokEnd - tokStart))
            let upper = token.uppercased()

            if token == "\\" {
                var lineEnd = tokEnd
                while lineEnd < len && ns.character(at: lineEnd) != 10 { lineEnd += 1 }
                let comment = ns.substring(with: NSRange(location: tokStart, length: lineEnd - tokStart))
                out += "<span class=\"cm\">\(escapeHTML(comment))</span>"
                i = lineEnd
                expectingDef = false
                continue
            }

            if token == "(" {
                var closeIdx = tokEnd
                while closeIdx < len && ns.character(at: closeIdx) != 41 { closeIdx += 1 }
                if closeIdx < len { closeIdx += 1 }
                let comment = ns.substring(with: NSRange(location: tokStart, length: closeIdx - tokStart))
                out += "<span class=\"cm\">\(escapeHTML(comment))</span>"
                i = closeIdx
                continue
            }

            if stringOpeners.contains(upper) {
                out += "<span class=\"kw\">\(escapeHTML(token))</span>"
                var strEnd = tokEnd
                if strEnd < len && ns.character(at: strEnd) == 32 { strEnd += 1 }
                while strEnd < len && ns.character(at: strEnd) != 34 { strEnd += 1 }
                if strEnd < len { strEnd += 1 }
                if strEnd > tokEnd {
                    let str = ns.substring(with: NSRange(location: tokEnd, length: strEnd - tokEnd))
                    out += "<span class=\"st\">\(escapeHTML(str))</span>"
                }
                i = strEnd
                expectingDef = false
                continue
            }

            if expectingDef {
                out += "<span class=\"df\">\(escapeHTML(token))</span>"
                expectingDef = false
                continue
            }

            if upper == ":" {
                out += "<span class=\"kw\">\(escapeHTML(token))</span>"
                expectingDef = true
            } else if keywords.contains(upper) {
                out += "<span class=\"kw\">\(escapeHTML(token))</span>"
            } else if isNumber(token) {
                out += "<span class=\"nm\">\(escapeHTML(token))</span>"
            } else {
                out += escapeHTML(token)
            }
        }
        return out
    }

    private static func isWhitespace(_ u: unichar) -> Bool {
        u == 32 || u == 9 || u == 10 || u == 13
    }

    private static func isNumber(_ token: String) -> Bool {
        let lower = token.lowercased()
        if lower.hasPrefix("0x") || lower.hasPrefix("-0x") {
            let hex = lower.hasPrefix("-") ? String(lower.dropFirst(3)) : String(lower.dropFirst(2))
            return !hex.isEmpty && hex.allSatisfy { $0.isHexDigit }
        }
        return Int64(token) != nil || Double(token) != nil
    }

    private static func escapeHTML(_ s: String) -> String {
        s.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
    }
}
