import Foundation
import Testing
@testable import KontrolCode

@Suite("Lectura de archivos .challenge")
struct ChallengeFileParserTests {
    @Test("Lee un reto válido con todas sus secciones")
    func parsesValidChallenge() throws {
        let challenge = try ChallengeFileParser.parse(Fixtures.challengeText())
        #expect(challenge.id == "fundamentos-ejemplo")
        #expect(challenge.route == .fundamentos)
        #expect(challenge.difficulty == .principiante)
        #expect(challenge.origin.kind == .original)
        #expect(challenge.statement == "Enunciado")
        #expect(challenge.starterCode == "func f() -> Int { 0 }")
        #expect(challenge.referenceSolution == "func f() -> Int { 1 }")
        #expect(challenge.hints.count == 2)
    }

    @Test("Elimina las líneas en blanco de los extremos de cada sección y conserva las interiores")
    func trimsBlankLines() throws {
        let text = Fixtures.challengeText(statement: "\n\nLínea 1\n\nLínea 2\n\n")
        let challenge = try ChallengeFileParser.parse(text)
        #expect(challenge.statement == "Línea 1\n\nLínea 2")
    }

    @Test("Acepta saltos de línea de Windows")
    func acceptsCRLF() throws {
        let text = Fixtures.challengeText().replacingOccurrences(of: "\n", with: "\r\n")
        #expect(try ChallengeFileParser.parse(text).id == "fundamentos-ejemplo")
    }

    @Test("Falla si falta una sección obligatoria", arguments: ChallengeFileParser.requiredSections)
    func missingSection(name: String) {
        let text = Fixtures.challengeText()
            .components(separatedBy: "\n")
            .reduce(into: (lines: [String](), skipping: false)) { state, line in
                if line.hasPrefix("::: ") { state.skipping = line == "::: \(name)" }
                if !state.skipping { state.lines.append(line) }
            }
            .lines.joined(separator: "\n")
        #expect(throws: ChallengeParseError.missingSection(name)) {
            try ChallengeFileParser.parse(text)
        }
    }

    @Test("Falla si una sección está repetida")
    func duplicateSection() {
        let text = Fixtures.challengeText() + "\n::: statement\nOtra vez"
        #expect(throws: ChallengeParseError.duplicateSection("statement")) {
            try ChallengeFileParser.parse(text)
        }
    }

    @Test("Falla con secciones desconocidas")
    func unknownSection() {
        let text = Fixtures.challengeText() + "\n::: extra\nalgo"
        #expect(throws: ChallengeParseError.unknownSection("extra")) {
            try ChallengeFileParser.parse(text)
        }
    }

    @Test("Falla si hay texto antes de la primera sección")
    func contentBeforeFirstSection() {
        #expect(throws: ChallengeParseError.contentBeforeFirstSection) {
            try ChallengeFileParser.parse("texto suelto\n" + Fixtures.challengeText())
        }
    }

    @Test("Falla con JSON de metadatos no válido")
    func invalidJSON() {
        let text = Fixtures.challengeText(meta: "{ no es json }")
        #expect {
            try ChallengeFileParser.parse(text)
        } throws: { error in
            guard case .invalidMetadata = error as? ChallengeParseError else { return false }
            return true
        }
    }
}

@Suite("Reglas editoriales de los retos")
struct ChallengeValidatorTests {
    private func expectInvalid(_ text: String, sourceLocation: SourceLocation = #_sourceLocation) {
        #expect(sourceLocation: sourceLocation) {
            try ChallengeFileParser.parse(text)
        } throws: { error in
            switch error as? ChallengeParseError {
            case .invalidMetadata, .invalidContent: true
            default: false
            }
        }
    }

    @Test("Rechaza identificadores con mayúsculas, espacios o barras", arguments: [
        "Fundamentos", "con espacio", "../salir", "doble--guion", "-inicio", "",
    ])
    func invalidIDs(id: String) {
        expectInvalid(Fixtures.challengeText(meta: Fixtures.metadataJSON(id: id)))
    }

    @Test("Exige al menos dos pistas", arguments: [[String](), ["Solo una"]])
    func needsTwoHints(hints: [String]) {
        expectInvalid(Fixtures.challengeText(meta: Fixtures.metadataJSON(hints: hints)))
    }

    @Test("Las adaptaciones deben citar su fuente")
    func adaptationNeedsSource() throws {
        expectInvalid(Fixtures.challengeText(meta: Fixtures.metadataJSON(originKind: "adaptation")))
        let valid = Fixtures.challengeText(meta: Fixtures.metadataJSON(
            originKind: "adaptation", sourceURL: "https://example.com/reto"))
        #expect(try ChallengeFileParser.parse(valid).origin.sourceURL != nil)
    }

    @Test("Los tests deben usar Swift Testing e importar Solution")
    func testsRequirements() {
        expectInvalid(Fixtures.challengeText(tests: "@testable import Solution\n@Test func a() {}"))
        expectInvalid(Fixtures.challengeText(tests: "import Testing\n@Test func a() {}"))
        expectInvalid(Fixtures.challengeText(tests: "import Testing\n@testable import Solution\nfunc a() {}"))
    }

    @Test("Rechaza secciones de código vacías")
    func emptyCode() {
        expectInvalid(Fixtures.challengeText(starter: "   "))
        expectInvalid(Fixtures.challengeText(solution: ""))
    }
}
