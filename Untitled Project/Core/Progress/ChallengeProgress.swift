import Foundation
import SwiftData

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

/// Progreso local de un reto. Todo se guarda en el Mac (sin sincronización en la nube).
@Model
final class ChallengeProgress {
    #Unique<ChallengeProgress>([\.challengeID])

    var challengeID: String
    /// Versión del reto con la que se empezó; permite detectar contenido actualizado.
    var contentVersion: Int
    var statusRaw: String
    var code: String
    var attempts: Int
    var revealedHints: Int
    var startedAt: Date
    var lastRunAt: Date?
    var completedAt: Date?

    init(challengeID: String, contentVersion: Int, code: String, startedAt: Date = .now) {
        self.challengeID = challengeID
        self.contentVersion = contentVersion
        self.statusRaw = ProgressStatus.inProgress.rawValue
        self.code = code
        self.attempts = 0
        self.revealedHints = 0
        self.startedAt = startedAt
    }

    var status: ProgressStatus {
        get { ProgressStatus(rawValue: statusRaw) ?? .inProgress }
        set { statusRaw = newValue.rawValue }
    }
}
