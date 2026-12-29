import Foundation

/// Errores al leer o validar un archivo `.challenge`.
nonisolated enum ChallengeParseError: Error, Equatable, Sendable, CustomStringConvertible {
    case missingSection(String)
    case duplicateSection(String)
    case unknownSection(String)
    case contentBeforeFirstSection
    case invalidMetadata(String)
    case invalidContent(String)

    var description: String {
        switch self {
        case .missingSection(let name): "Falta la sección '\(name)'."
        case .duplicateSection(let name): "La sección '\(name)' está repetida."
        case .unknownSection(let name): "Sección desconocida '\(name)'."
        case .contentBeforeFirstSection: "Hay contenido antes de la primera sección."
        case .invalidMetadata(let detail): "Metadatos no válidos: \(detail)"
        case .invalidContent(let detail): "Contenido no válido: \(detail)"
        }
    }
}

/// Lee el formato `.challenge`: un único archivo de texto con secciones delimitadas por
/// líneas `::: nombre`. Se eligió este formato para que contribuir un reto no obligue a
/// escapar código Swift dentro de JSON.
///
/// ```
/// ::: meta
/// { ...JSON... }
/// ::: statement
/// Markdown del enunciado
/// ::: starter
/// Código inicial
/// ::: tests
/// Tests con Swift Testing
/// ::: solution
/// Solución de referencia (solo para CI)
/// ```
nonisolated enum ChallengeFileParser {
    static let requiredSections = ["meta", "statement", "starter", "tests", "solution"]
    private static let marker = "::: "

    static func parse(_ text: String) throws(ChallengeParseError) -> Challenge {
        let sections = try splitSections(text)
        for name in requiredSections where sections[name] == nil {
            throw .missingSection(name)
        }

        let metadata: ChallengeMetadata
        do {
            metadata = try JSONDecoder().decode(ChallengeMetadata.self, from: Data(sections["meta", default: ""].utf8))
        } catch {
            throw .invalidMetadata(String(describing: error))
        }

        let challenge = Challenge(
            id: metadata.id,
            version: metadata.version,
            number: metadata.number,
            title: metadata.title,
            summary: metadata.summary,
            route: metadata.route,
            difficulty: metadata.difficulty,
            origin: metadata.origin,
            objectives: metadata.objectives,
            signature: metadata.signature,
            estimatedMinutes: metadata.estimatedMinutes,
            hints: metadata.hints,
            rubric: metadata.rubric,
            statement: sections["statement", default: ""],
            starterCode: sections["starter", default: ""],
            testCode: sections["tests", default: ""],
            referenceSolution: sections["solution", default: ""]
        )
        try ChallengeValidator.validate(challenge)
        return challenge
    }

    /// Divide el texto en secciones. El contenido de cada sección se devuelve sin líneas
    /// en blanco al principio ni al final.
    static func splitSections(_ text: String) throws(ChallengeParseError) -> [String: String] {
        var sections: [String: String] = [:]
        var currentName: String?
        var currentLines: [Substring] = []

        func flush() {
            guard let currentName else { return }
            sections[currentName] = trimBlankLines(currentLines)
        }

        let normalized = text.replacingOccurrences(of: "\r\n", with: "\n")
        for line in normalized.split(separator: "\n", omittingEmptySubsequences: false) {
            if line.hasPrefix(marker) {
                flush()
                let name = line.dropFirst(marker.count).trimmingCharacters(in: .whitespaces)
                guard requiredSections.contains(name) else { throw .unknownSection(name) }
                guard sections[name] == nil else { throw .duplicateSection(name) }
                currentName = name
                currentLines = []
            } else if currentName == nil {
                if !line.trimmingCharacters(in: .whitespaces).isEmpty {
                    throw .contentBeforeFirstSection
                }
            } else {
                currentLines.append(line)
            }
        }
        flush()
        return sections
    }

    private static func trimBlankLines(_ lines: [Substring]) -> String {
        let isBlank: (Substring) -> Bool = { $0.trimmingCharacters(in: .whitespaces).isEmpty }
        guard let first = lines.firstIndex(where: { !isBlank($0) }),
              let last = lines.lastIndex(where: { !isBlank($0) }) else { return "" }
        return lines[first...last].joined(separator: "\n")
    }
}

/// Reglas editoriales que todo reto debe cumplir antes de entrar en el catálogo.
nonisolated enum ChallengeValidator {
    static func validate(_ challenge: Challenge) throws(ChallengeParseError) {
        let idPattern = /^[a-z0-9]+(-[a-z0-9]+)*$/
        guard challenge.id.wholeMatch(of: idPattern) != nil else {
            throw .invalidMetadata("el identificador '\(challenge.id)' debe usar minúsculas, números y guiones")
        }
        guard challenge.version >= 1 else { throw .invalidMetadata("la versión debe ser ≥ 1") }
        guard challenge.number >= 1 else { throw .invalidMetadata("el número debe ser ≥ 1") }
        guard challenge.estimatedMinutes > 0 else { throw .invalidMetadata("la duración estimada debe ser > 0") }
        try requireText(challenge.title, "title")
        try requireText(challenge.summary, "summary")
        try requireText(challenge.signature, "signature")
        try requireText(challenge.origin.author, "origin.author")
        try requireText(challenge.origin.license, "origin.license")
        guard !challenge.objectives.isEmpty else { throw .invalidMetadata("faltan objetivos") }
        guard !challenge.rubric.isEmpty else { throw .invalidMetadata("falta la rúbrica") }
        guard challenge.hints.count >= 2 else {
            throw .invalidMetadata("se necesitan al menos 2 pistas (conceptual y de estrategia)")
        }
        if challenge.origin.kind == .adaptation, challenge.origin.sourceURL == nil {
            throw .invalidMetadata("las adaptaciones deben indicar sourceURL")
        }

        for (value, field) in [(challenge.statement, "statement"), (challenge.starterCode, "starter"),
                               (challenge.referenceSolution, "solution")]
        where value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw .invalidContent("la sección '\(field)' está vacía")
        }
        guard challenge.testCode.contains("import Testing") else {
            throw .invalidContent("los tests deben usar Swift Testing (import Testing)")
        }
        guard challenge.testCode.contains("@testable import Solution") else {
            throw .invalidContent("los tests deben importar el módulo Solution")
        }
        guard challenge.testCode.contains("@Test") else {
            throw .invalidContent("los tests deben contener al menos un @Test")
        }
    }

    private static func requireText(_ value: String, _ field: String) throws(ChallengeParseError) {
        if value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw .invalidMetadata("el campo '\(field)' está vacío")
        }
    }
}
