import Foundation

/// Estado de un reto para el alumno.
nonisolated enum ProgressStatus: String, Codable, Sendable, CaseIterable {
    case available
    case inProgress
    case completed

    var title: LocalizedStringResource {
        switch self {
        case .available: LocalizedStringResource("Disponible", comment: "Challenge status: not started yet")
        case .inProgress: LocalizedStringResource("En curso", comment: "Challenge status: started but not completed")
        case .completed: LocalizedStringResource("Completado", comment: "Challenge status: all tests passed")
        }
    }
}
