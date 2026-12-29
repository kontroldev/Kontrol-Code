import Foundation

/// Bloque de Markdown soportado en los enunciados. `Text` de SwiftUI solo interpreta
/// Markdown en línea, así que los bloques (títulos, código, tablas, listas) se separan aquí.
nonisolated enum MarkdownBlock: Equatable, Sendable {
    case heading(level: Int, text: String)
    case paragraph(String)
    case code(String)
    case bulletList([String])
    case numberedList([String])
    case table(header: [String], rows: [[String]])
}

nonisolated enum MarkdownBlockParser {
    static func parse(_ markdown: String) -> [MarkdownBlock] {
        var blocks: [MarkdownBlock] = []
        var paragraph: [String] = []
        let lines = markdown.replacingOccurrences(of: "\r\n", with: "\n").components(separatedBy: "\n")
        var index = 0

        func flushParagraph() {
            if !paragraph.isEmpty {
                blocks.append(.paragraph(paragraph.joined(separator: " ")))
                paragraph = []
            }
        }

        while index < lines.count {
            let line = lines[index]
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            if trimmed.hasPrefix("```") {
                flushParagraph()
                var code: [String] = []
                index += 1
                while index < lines.count, !lines[index].trimmingCharacters(in: .whitespaces).hasPrefix("```") {
                    code.append(lines[index])
                    index += 1
                }
                blocks.append(.code(code.joined(separator: "\n")))
                index += 1
                continue
            }

            if trimmed.isEmpty {
                flushParagraph()
            } else if let heading = trimmed.wholeMatch(of: /(?<hashes>#{1,6})\s+(?<text>.+)/) {
                flushParagraph()
                blocks.append(.heading(level: heading.hashes.count, text: String(heading.text)))
            } else if trimmed.hasPrefix("|") {
                flushParagraph()
                var tableLines: [String] = []
                while index < lines.count, lines[index].trimmingCharacters(in: .whitespaces).hasPrefix("|") {
                    tableLines.append(lines[index].trimmingCharacters(in: .whitespaces))
                    index += 1
                }
                blocks.append(table(from: tableLines))
                continue
            } else if isBullet(trimmed) {
                flushParagraph()
                var items: [String] = []
                while index < lines.count, isBullet(lines[index].trimmingCharacters(in: .whitespaces)) {
                    items.append(String(lines[index].trimmingCharacters(in: .whitespaces).dropFirst(2)))
                    index += 1
                }
                blocks.append(.bulletList(items))
                continue
            } else if trimmed.firstMatch(of: /^\d+\.\s/) != nil {
                flushParagraph()
                var items: [String] = []
                while index < lines.count,
                      let match = lines[index].trimmingCharacters(in: .whitespaces).wholeMatch(of: /\d+\.\s+(?<text>.*)/) {
                    items.append(String(match.text))
                    index += 1
                }
                blocks.append(.numberedList(items))
                continue
            } else {
                paragraph.append(trimmed)
            }
            index += 1
        }
        flushParagraph()
        return blocks
    }

    private static func isBullet(_ line: String) -> Bool {
        line.hasPrefix("- ") || line.hasPrefix("* ")
    }

    private static func cells(_ line: String) -> [String] {
        var content = Substring(line)
        if content.hasPrefix("|") { content = content.dropFirst() }
        if content.hasSuffix("|") { content = content.dropLast() }
        return content.split(separator: "|", omittingEmptySubsequences: false)
            .map { $0.trimmingCharacters(in: .whitespaces) }
    }

    private static func table(from lines: [String]) -> MarkdownBlock {
        let rows = lines.map(cells)
        guard let header = rows.first else { return .table(header: [], rows: []) }
        // Se descarta la fila separadora (|---|---|).
        let body = rows.dropFirst().filter { row in
            !row.allSatisfy { $0.wholeMatch(of: /:?-{3,}:?/) != nil }
        }
        return .table(header: header, rows: Array(body))
    }
}
