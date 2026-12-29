import Foundation

/// Ruta de aprendizaje a la que pertenece un reto (Product Discovery, p.3).
nonisolated enum ChallengeRoute: String, Codable, CaseIterable, Sendable, Identifiable {
    case fundamentos
    case idiomatico = "swift-idiomatico"
    case avanzado = "swift-avanzado"
    case testing

    var id: String { rawValue }

    var title: String {
        switch self {
        case .fundamentos: "Fundamentos"
        case .idiomatico: "Swift idiomático"
        case .avanzado: "Swift avanzado"
        case .testing: "Testing"
        }
    }
}

/// Nivel de dificultad mostrado al alumno.
nonisolated enum ChallengeDifficulty: String, Codable, CaseIterable, Sendable, Comparable {
    case principiante
    case intermedio
    case avanzado

    var title: String {
        switch self {
        case .principiante: "Principiante"
        case .intermedio: "Intermedio"
        case .avanzado: "Avanzado"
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
