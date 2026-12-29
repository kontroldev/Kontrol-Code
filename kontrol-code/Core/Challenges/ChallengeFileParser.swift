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
        case .missingSection(let name):
            String(localized: "Falta la sección '\(name)'.",
                   comment: "Challenge file error. The variable is a section name such as 'tests'; keep it unchanged.")
        case .duplicateSection(let name):
            String(localized: "La sección '\(name)' está repetida.",
                   comment: "Challenge file error. The variable is a section name; keep it unchanged.")
        case .unknownSection(let name):
            String(localized: "Sección desconocida '\(name)'.",
                   comment: "Challenge file error. The variable is a section name; keep it unchanged.")
        case .contentBeforeFirstSection:
            String(localized: "Hay contenido antes de la primera sección.",
                   comment: "Challenge file error: text appears before the first '::: section' marker")
        case .invalidMetadata(let detail):
            String(localized: "Metadatos no válidos: \(detail)",
                   comment: "Challenge file error. The variable describes the problem in the metadata.")
        case .invalidContent(let detail):
            String(localized: "Contenido no válido: \(detail)",
                   comment: "Challenge file error. The variable describes the problem in the content.")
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

        let statement = sections["statement", default: ""]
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
            statement: statement,
            statementBlocks: MarkdownBlockParser.parse(statement),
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
            throw .invalidMetadata(String(localized: "el identificador '\(challenge.id)' debe usar minúsculas, números y guiones", comment: "Validation detail, lowercase. The variable is the challenge identifier."))
        }
        guard challenge.version >= 1 else { throw .invalidMetadata(String(localized: "la versión debe ser ≥ 1", comment: "Validation detail, lowercase: the challenge version must be at least 1")) }
        guard challenge.number >= 1 else { throw .invalidMetadata(String(localized: "el número debe ser ≥ 1", comment: "Validation detail, lowercase: the challenge number must be at least 1")) }
        guard challenge.estimatedMinutes > 0 else { throw .invalidMetadata(String(localized: "la duración estimada debe ser > 0", comment: "Validation detail, lowercase: the estimated duration must be positive")) }
        try requireText(challenge.title, "title")
        try requireText(challenge.summary, "summary")
        try requireText(challenge.signature, "signature")
        try requireText(challenge.origin.author, "origin.author")
        try requireText(challenge.origin.license, "origin.license")
        guard !challenge.objectives.isEmpty else { throw .invalidMetadata(String(localized: "faltan objetivos", comment: "Validation detail, lowercase: the challenge has no learning objectives")) }
        guard !challenge.rubric.isEmpty else { throw .invalidMetadata(String(localized: "falta la rúbrica", comment: "Validation detail, lowercase: the challenge has no review rubric")) }
        guard challenge.hints.count >= 2 else {
            throw .invalidMetadata(String(localized: "se necesitan al menos 2 pistas (conceptual y de estrategia)", comment: "Validation detail, lowercase: at least two hints are required"))
        }
        if challenge.origin.kind == .adaptation, challenge.origin.sourceURL == nil {
            throw .invalidMetadata(String(localized: "las adaptaciones deben indicar sourceURL", comment: "Validation detail, lowercase. 'sourceURL' is a field name; keep it unchanged."))
        }

        for (value, field) in [(challenge.statement, "statement"), (challenge.starterCode, "starter"),
                               (challenge.referenceSolution, "solution")]
        where value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw .invalidContent(String(localized: "la sección '\(field)' está vacía", comment: "Validation detail, lowercase. The variable is a section name; keep it unchanged."))
        }
        guard challenge.testCode.contains("import Testing") else {
            throw .invalidContent(String(localized: "los tests deben usar Swift Testing (import Testing)", comment: "Validation detail, lowercase. Keep 'import Testing' unchanged."))
        }
        guard challenge.testCode.contains("@testable import Solution") else {
            throw .invalidContent(String(localized: "los tests deben importar el módulo Solution", comment: "Validation detail, lowercase. 'Solution' is a module name; keep it unchanged."))
        }
        guard challenge.testCode.contains("@Test") else {
            throw .invalidContent(String(localized: "los tests deben contener al menos un @Test", comment: "Validation detail, lowercase. Keep '@Test' unchanged."))
        }
    }

    private static func requireText(_ value: String, _ field: String) throws(ChallengeParseError) {
        if value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw .invalidMetadata(String(localized: "el campo '\(field)' está vacío", comment: "Validation detail, lowercase. The variable is a field name; keep it unchanged."))
        }
    }
}
