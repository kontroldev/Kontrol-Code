import Foundation
import Testing
@testable import KontrolCode

@Suite("Markdown de los enunciados")
struct MarkdownBlockParserTests {
    @Test("Separa títulos, párrafos, código, listas y tablas")
    func parsesBlocks() {
        let markdown = """
        Primera línea
        continúa aquí.

        ### Ejemplo

        ```
        let a = 1

        let b = 2
        ```

        - uno
        - dos

        1. primero
        2. segundo

        | Edad | Resultado |
        |---|---|
        | 0 a 12 | `"infancia"` |
        """
        #expect(MarkdownBlockParser.parse(markdown) == [
            .paragraph("Primera línea continúa aquí."),
            .heading(level: 3, text: "Ejemplo"),
            .code("let a = 1\n\nlet b = 2"),
            .bulletList(["uno", "dos"]),
            .numberedList(["primero", "segundo"]),
            .table(header: ["Edad", "Resultado"], rows: [["0 a 12", "`\"infancia\"`"]]),
        ])
    }

    @Test("Un bloque de código sin cerrar llega hasta el final")
    func unclosedCode() {
        #expect(MarkdownBlockParser.parse("```\nlet a = 1") == [.code("let a = 1")])
    }

    @Test("Un texto vacío no produce bloques")
    func empty() {
        #expect(MarkdownBlockParser.parse("\n\n").isEmpty)
    }

    @Test("Todos los enunciados del catálogo producen al menos un bloque")
    func bundledStatements() throws {
        let catalog = try ChallengeCatalogLoader.load(from: .main)
        for challenge in catalog.challenges {
            #expect(!MarkdownBlockParser.parse(challenge.statement).isEmpty, "\(challenge.id)")
        }
    }
}

@Suite("Sangría del editor")
struct CodeIndentationTests {
    @Test("Copia la sangría de la línea actual", arguments: [
        ("func f() {\n    return 1", 20, "    "),
        ("sin sangría", 3, ""),
        ("\tcon tab", 2, "\t"),
        ("", 0, ""),
    ])
    func leadingWhitespace(text: String, location: Int, expected: String) {
        #expect(CodeIndentation.leadingWhitespace(ofLineContaining: location, in: text) == expected)
    }

    @Test("Tolera posiciones fuera de rango")
    func outOfRange() {
        #expect(CodeIndentation.leadingWhitespace(ofLineContaining: 999, in: "  a") == "  ")
        #expect(CodeIndentation.leadingWhitespace(ofLineContaining: -5, in: "  a") == "  ")
    }
}
