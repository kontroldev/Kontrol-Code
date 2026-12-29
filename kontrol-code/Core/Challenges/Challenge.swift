import Foundation

/// Ruta de aprendizaje a la que pertenece un reto (Product Discovery, p.3).
nonisolated enum ChallengeRoute: String, Codable, CaseIterable, Sendable, Identifiable {
    case fundamentos
    case intermedio = "swift-intermedio"
    case avanzado = "swift-avanzado"
    case testing

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .fundamentos: LocalizedStringResource("Fundamentos", comment: "Learning route name: Swift fundamentals")
        case .intermedio: LocalizedStringResource("Swift intermedio", comment: "Learning route name: intermediate Swift")
        case .avanzado: LocalizedStringResource("Swift avanzado", comment: "Learning route name: advanced Swift")
        case .testing: LocalizedStringResource("Testing", comment: "Learning route name: software testing")
        }
    }
}

/// Nivel de dificultad mostrado al alumno.
nonisolated enum ChallengeDifficulty: String, Codable, CaseIterable, Sendable, Comparable {
    case principiante
    case intermedio
    case avanzado

    var title: LocalizedStringResource {
        switch self {
        case .principiante: LocalizedStringResource("Principiante", comment: "Challenge difficulty level: beginner")
        case .intermedio: LocalizedStringResource("Intermedio", comment: "Challenge difficulty level: intermediate")
        case .avanzado: LocalizedStringResource("Avanzado", comment: "Challenge difficulty level: advanced")
        }
    }

    /// Versión en mayúsculas para la etiqueta de dificultad.
    var badgeTitle: LocalizedStringResource {
        switch self {
        case .principiante: LocalizedStringResource("PRINCIPIANTE", comment: "Uppercase badge for the beginner difficulty level")
        case .intermedio: LocalizedStringResource("INTERMEDIO", comment: "Uppercase badge for the intermediate difficulty level")
        case .avanzado: LocalizedStringResource("AVANZADO", comment: "Uppercase badge for the advanced difficulty level")
        }
    }

    private var rank: Int {
        switch self {
        case .principiante: 0
        case .intermedio: 1
        case .avanzado: 2
        }
    }

    static func < (lhs: Self, rhs: Self) -> Bool { lhs.rank < rhs.rank }
}

/// Procedencia y licencia de un reto. Las adaptaciones deben citar su fuente.
nonisolated struct ChallengeOrigin: Codable, Sendable, Hashable {
    enum Kind: String, Codable, Sendable {
        case original
        case adaptation
    }

    var kind: Kind
    var author: String
    var license: String
    var sourceURL: URL?
}

/// Contrato completo de un reto (Product Discovery, p.3 "Contrato de un reto").
///
/// `referenceSolution` existe para validar el reto en CI; la app nunca la muestra.
nonisolated struct Challenge: Identifiable, Sendable, Hashable {
    var id: String
    var version: Int
    var number: Int
    var title: String
    var summary: String
    var route: ChallengeRoute
    var difficulty: ChallengeDifficulty
    var origin: ChallengeOrigin
    var objectives: [String]
    var signature: String
    var estimatedMinutes: Int
    /// Pistas graduales: la primera es conceptual, la segunda de estrategia.
    var hints: [String]
    var rubric: [String]
    var statement: String
    /// Enunciado ya dividido en bloques de Markdown. Se calcula una vez al cargar el reto
    /// para no volver a analizarlo cada vez que se redibuja el laboratorio.
    var statementBlocks: [MarkdownBlock]
    var starterCode: String
    var testCode: String
    var referenceSolution: String
}

/// Metadatos en JSON de la sección `::: meta` de un archivo `.challenge`.
nonisolated struct ChallengeMetadata: Codable, Sendable, Equatable {
    var id: String
    var version: Int
    var number: Int
    var title: String
    var summary: String
    var route: ChallengeRoute
    var difficulty: ChallengeDifficulty
    var origin: ChallengeOrigin
    var objectives: [String]
    var signature: String
    var estimatedMinutes: Int
    var hints: [String]
    var rubric: [String]
}
