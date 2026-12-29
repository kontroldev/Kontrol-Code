import SwiftUI

/// Muestra los bloques de Markdown de un enunciado con estilos nativos.
struct MarkdownView: View {
    let blocks: [MarkdownBlock]

    /// Usa bloques ya analizados (p. ej. `Challenge.statementBlocks`): es lo habitual,
    /// porque evita repetir el análisis cada vez que se crea la vista.
    init(blocks: [MarkdownBlock]) {
        self.blocks = blocks
    }

    init(_ markdown: String) {
        blocks = MarkdownBlockParser.parse(markdown)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            ForEach(Array(blocks.enumerated()), id: \.offset) { _, block in
                view(for: block)
            }
        }
        .textSelection(.enabled)
    }

    @ViewBuilder
    private func view(for block: MarkdownBlock) -> some View {
        switch block {
        case .heading(let level, let text):
            Text(inline(text))
                .font(level <= 2 ? .title3.bold() : .headline)
                .accessibilityAddTraits(.isHeader)
        case .paragraph(let text):
            Text(inline(text))
                .fixedSize(horizontal: false, vertical: true)
        case .code(let code):
            Text(code)
                .font(.system(.callout, design: .monospaced))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(10)
                .background(.quaternary.opacity(0.6), in: .rect(cornerRadius: 8))
        case .bulletList(let items):
            list(items) { _ in "•" }
        case .numberedList(let items):
            list(items) { "\($0 + 1)." }
        case .table(let header, let rows):
            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 6) {
                GridRow {
                    ForEach(Array(header.enumerated()), id: \.offset) { _, cell in
                        Text(inline(cell)).bold()
                    }
                }
                Divider()
                ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                    GridRow {
                        ForEach(Array(row.enumerated()), id: \.offset) { _, cell in
                            Text(inline(cell))
                        }
                    }
                }
            }
            .padding(10)
            .background(.quaternary.opacity(0.3), in: .rect(cornerRadius: 8))
        }
    }

    private func list(_ items: [String], marker: @escaping (Int) -> String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(marker(index)).foregroundStyle(.secondary)
                    Text(inline(item)).fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private func inline(_ text: String) -> AttributedString {
        (try? AttributedString(
            markdown: text,
            options: .init(interpretedSyntax: .inlineOnlyPreservingWhitespace)
        )) ?? AttributedString(text)
    }
}

#Preview {
    MarkdownView("""
    Implementa una función.

    ### Ejemplo

    ```
    lifeStage(forAge: 13)  // "adolescencia"
    ```

    | Edad | Resultado |
    |---|---|
    | 0 a 12 | `"infancia"` |

    - Primer punto
    - Segundo punto
    """)
    .padding()
}
