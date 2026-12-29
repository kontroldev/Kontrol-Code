import Foundation
import SwiftData

/// Modelo vigente del progreso. Las vistas y el almacén usan este alias para que un cambio de
/// versión del esquema solo obligue a actualizar esta línea.
typealias ChallengeProgress = ProgressSchemaV1.ChallengeProgress

extension ProgressSchemaV1 {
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
}
