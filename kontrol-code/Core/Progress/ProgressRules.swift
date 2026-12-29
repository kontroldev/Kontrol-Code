import Foundation

/// Reglas puras de progreso, separadas de SwiftData para poder probarlas directamente.
nonisolated enum ProgressRules {
    /// Estado tras una ejecución. Completar es definitivo: un fallo posterior (por ejemplo,
    /// al experimentar con otra solución) no borra un reto ya superado.
    static func status(after outcome: RunOutcome, current: ProgressStatus) -> ProgressStatus {
        if current == .completed || outcome == .passed { return .completed }
        return .inProgress
    }

    /// Solo cuentan como intentos las ejecuciones que llegan a evaluar el código del alumno.
    static func countsAsAttempt(_ outcome: RunOutcome) -> Bool {
        switch outcome {
        case .passed, .testsFailed, .compilationFailed, .crashed, .timedOut, .outputLimitExceeded: true
        case .toolchainUnavailable, .infrastructureError: false
        }
    }

    /// Número de pistas visibles tras pedir una más, sin superar las disponibles.
    static func revealNextHint(revealed: Int, available: Int) -> Int {
        min(max(revealed, 0) + 1, max(available, 0))
    }
}

/// Resumen del progreso en la ruta de Swift.
nonisolated struct ProgressSummary: Sendable, Equatable {
    var completed: Int
    var total: Int

    init(statuses: [String: ProgressStatus], challengeIDs: [String]) {
        total = challengeIDs.count
        completed = challengeIDs.count { statuses[$0] == .completed }
    }

    var fraction: Double { total == 0 ? 0 : Double(completed) / Double(total) }
    var percentText: String { "\(Int((fraction * 100).rounded()))%" }
}

/// Decide qué reto mostrar en "Tu siguiente paso".
nonisolated enum NextStepPlanner {
    struct Entry: Sendable, Equatable {
        var challengeID: String
        var status: ProgressStatus
        var lastActivity: Date?
    }

    /// 1. El reto en curso con actividad más reciente.
    /// 2. Si no hay ninguno, el primer reto no completado en el orden del catálogo.
    /// 3. `nil` si todo está completado.
    static func next(orderedIDs: [String], entries: [String: Entry]) -> String? {
        let inProgress = orderedIDs
            .compactMap { entries[$0] }
            .filter { $0.status == .inProgress }
            .max { ($0.lastActivity ?? .distantPast) < ($1.lastActivity ?? .distantPast) }
        if let inProgress { return inProgress.challengeID }
        return orderedIDs.first { entries[$0]?.status != .completed }
    }
}
