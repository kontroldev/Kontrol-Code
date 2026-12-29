import Foundation
import OSLog
import SwiftData

/// Acceso al progreso guardado. Centraliza las escrituras para que las vistas no
/// manipulen el modelo directamente.
@MainActor
final class ProgressStore {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func progress(for challengeID: String) -> ChallengeProgress? {
        var descriptor = FetchDescriptor<ChallengeProgress>(predicate: #Predicate { $0.challengeID == challengeID })
        descriptor.fetchLimit = 1
        return try? context.fetch(descriptor).first
    }

    func allProgress() -> [ChallengeProgress] {
        (try? context.fetch(FetchDescriptor<ChallengeProgress>())) ?? []
    }

    /// Devuelve el progreso del reto, creándolo con el código inicial si no existe.
    @discardableResult
    func startIfNeeded(_ challenge: Challenge, now: Date = .now) -> ChallengeProgress {
        if let existing = progress(for: challenge.id) { return existing }
        let progress = ChallengeProgress(
            challengeID: challenge.id,
            contentVersion: challenge.version,
            code: challenge.starterCode,
            startedAt: now
        )
        context.insert(progress)
        save()
        return progress
    }

    func saveCode(_ code: String, for challenge: Challenge) {
        let progress = startIfNeeded(challenge)
        guard progress.code != code else { return }
        progress.code = code
        save()
    }

    func resetCode(for challenge: Challenge) {
        saveCode(challenge.starterCode, for: challenge)
    }

    func record(_ report: RunReport, for challenge: Challenge, now: Date = .now) {
        let progress = startIfNeeded(challenge)
        guard ProgressRules.countsAsAttempt(report.outcome) else { return }
        progress.attempts += 1
        progress.lastRunAt = now
        let newStatus = ProgressRules.status(after: report.outcome, current: progress.status)
        if newStatus == .completed && progress.completedAt == nil {
            progress.completedAt = now
        }
        progress.status = newStatus
        save()
    }

    func revealNextHint(for challenge: Challenge) {
        let progress = startIfNeeded(challenge)
        progress.revealedHints = ProgressRules.revealNextHint(
            revealed: progress.revealedHints,
            available: challenge.hints.count
        )
        save()
    }

    /// Borra todo el progreso local (Ajustes → Privacidad).
    func deleteAll() {
        try? context.delete(model: ChallengeProgress.self)
        save()
    }

    private func save() {
        do {
            try context.save()
        } catch {
            // No se registra el contenido del modelo: puede incluir el código del alumno.
            Self.logger.error("No se pudo guardar el progreso: \(error.localizedDescription, privacy: .public)")
        }
    }

    private static let logger = Logger(subsystem: "com.kontroldev.KontrolCode", category: "Progress")
}
