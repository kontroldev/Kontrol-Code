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
        try? fetchProgress(for: challengeID)
    }

    func allProgress() -> [ChallengeProgress] {
        (try? context.fetch(FetchDescriptor<ChallengeProgress>())) ?? []
    }

    /// Devuelve el progreso del reto, creándolo con el código inicial si no existe.
    ///
    /// Si la consulta falla devuelve `nil` y **no** inserta nada: con `#Unique`, insertar un
    /// registro nuevo sustituiría al existente y se perdería el código guardado del alumno.
    @discardableResult
    func startIfNeeded(_ challenge: Challenge, now: Date = .now) -> ChallengeProgress? {
        let existing: ChallengeProgress?
        do {
            existing = try fetchProgress(for: challenge.id)
        } catch {
            Self.logger.error("No se pudo leer el progreso: \(error.localizedDescription, privacy: .public)")
            return nil
        }
        if let existing { return existing }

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
        guard let progress = startIfNeeded(challenge), progress.code != code else { return }
        progress.code = code
        save()
    }

    func resetCode(for challenge: Challenge) {
        saveCode(challenge.starterCode, for: challenge)
    }

    func record(_ report: RunReport, for challenge: Challenge, now: Date = .now) {
        guard let progress = startIfNeeded(challenge),
              ProgressRules.countsAsAttempt(report.outcome) else { return }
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
        guard let progress = startIfNeeded(challenge) else { return }
        progress.revealedHints = ProgressRules.revealNextHint(
            revealed: progress.revealedHints,
            available: challenge.hints.count
        )
        save()
    }

    /// Borra todo el progreso local (Ajustes → Privacidad).
    func deleteAll() {
        do {
            try context.delete(model: ChallengeProgress.self)
        } catch {
            Self.logger.error("No se pudo borrar el progreso: \(error.localizedDescription, privacy: .public)")
        }
        save()
    }

    private func fetchProgress(for challengeID: String) throws -> ChallengeProgress? {
        var descriptor = FetchDescriptor<ChallengeProgress>(predicate: #Predicate { $0.challengeID == challengeID })
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    private func save() {
        do {
            try context.save()
        } catch {
            // No se registra el contenido del modelo: puede incluir el código del alumno.
            Self.logger.error("No se pudo guardar el progreso: \(error.localizedDescription, privacy: .public)")
        }
    }

    nonisolated static let logger = Logger(subsystem: "com.kontroldev.KontrolCode", category: "Progress")
}
