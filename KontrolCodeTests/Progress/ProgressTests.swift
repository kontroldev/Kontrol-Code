import Foundation
import SwiftData

import Testing
@testable import KontrolCode

@Suite("Reglas de progreso")
struct ProgressRulesTests {
    @Test("Superar los tests completa el reto")
    func passCompletes() {
        #expect(ProgressRules.status(after: .passed, current: .inProgress) == .completed)
        #expect(ProgressRules.status(after: .passed, current: .available) == .completed)
    }

    @Test("Un fallo posterior no quita el reto completado", arguments: [
        RunOutcome.testsFailed, .compilationFailed, .crashed, .timedOut, .outputLimitExceeded,
    ])
    func completionIsSticky(outcome: RunOutcome) {
        #expect(ProgressRules.status(after: outcome, current: .completed) == .completed)
    }

    @Test("Un fallo deja el reto en curso")
    func failureKeepsInProgress() {
        #expect(ProgressRules.status(after: .testsFailed, current: .available) == .inProgress)
    }

    @Test("Los problemas del entorno no cuentan como intento")
    func attempts() {
        #expect(ProgressRules.countsAsAttempt(.testsFailed))
        #expect(ProgressRules.countsAsAttempt(.compilationFailed))
        #expect(!ProgressRules.countsAsAttempt(.toolchainUnavailable("x")))
        #expect(!ProgressRules.countsAsAttempt(.infrastructureError("x")))
    }

    @Test("Las pistas se revelan de una en una sin pasar del total", arguments: [
        (0, 2, 1), (1, 2, 2), (2, 2, 2), (-3, 2, 1), (0, 0, 0),
    ])
    func hints(revealed: Int, available: Int, expected: Int) {
        #expect(ProgressRules.revealNextHint(revealed: revealed, available: available) == expected)
    }
}

@Suite("Resumen de progreso")
struct ProgressSummaryTests {
    @Test("Cuenta solo los retos completados del conjunto indicado")
    func counts() {
        let summary = ProgressSummary(
            statuses: ["a": .completed, "b": .inProgress, "z": .completed],
            challengeIDs: ["a", "b", "c", "d"]
        )
        #expect(summary.completed == 1)
        #expect(summary.total == 4)
        #expect(summary.fraction == 0.25)
        #expect(summary.percentText == "25%")
    }

    @Test("Un catálogo vacío no divide entre cero")
    func emptyCatalog() {
        let summary = ProgressSummary(statuses: [:], challengeIDs: [])
        #expect(summary.fraction == 0)
        #expect(summary.percentText == "0%")
    }
}

@Suite("Siguiente paso")
struct NextStepPlannerTests {
    let ids = ["a", "b", "c"]

    private func entry(_ id: String, _ status: ProgressStatus, _ seconds: TimeInterval? = nil) -> NextStepPlanner.Entry {
        .init(challengeID: id, status: status, lastActivity: seconds.map { Date(timeIntervalSince1970: $0) })
    }

    @Test("Sin progreso propone el primer reto")
    func firstChallenge() {
        #expect(NextStepPlanner.next(orderedIDs: ids, entries: [:]) == "a")
    }

    @Test("Prioriza el reto en curso con actividad más reciente")
    func mostRecentInProgress() {
        let entries = ["a": entry("a", .inProgress, 10), "c": entry("c", .inProgress, 50)]
        #expect(NextStepPlanner.next(orderedIDs: ids, entries: entries) == "c")
    }

    @Test("Si no hay retos en curso, propone el primero sin completar")
    func firstNotCompleted() {
        let entries = ["a": entry("a", .completed), "b": entry("b", .completed)]
        #expect(NextStepPlanner.next(orderedIDs: ids, entries: entries) == "c")
    }

    @Test("Devuelve nil si todo está completado")
    func allCompleted() {
        let entries = Dictionary(uniqueKeysWithValues: ids.map { ($0, entry($0, .completed)) })
        #expect(NextStepPlanner.next(orderedIDs: ids, entries: entries) == nil)
    }
}

@Suite("Almacén de progreso (SwiftData)")
@MainActor
struct ProgressStoreTests {
    let container: ModelContainer
    let store: ProgressStore
    let challenge: Challenge

    init() throws {
        container = try ModelContainer(
            for: ChallengeProgress.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        store = ProgressStore(context: container.mainContext)
        challenge = try Fixtures.challenge()
    }

    @Test("Empieza un reto con el código inicial una sola vez")
    func startIfNeeded() throws {
        let first = try #require(store.startIfNeeded(challenge))
        first.code = "modificado"
        let second = try #require(store.startIfNeeded(challenge))
        #expect(second.code == "modificado")
        #expect(store.allProgress().count == 1)
        #expect(first.status == .inProgress)
        #expect(first.contentVersion == challenge.version)
    }

    @Test("Registra intentos y completa el reto con su fecha")
    func recordsRuns() {
        let date = Date(timeIntervalSince1970: 1_000)
        store.record(Fixtures.report(.testsFailed), for: challenge, now: date)
        store.record(Fixtures.report(.passed), for: challenge, now: date)
        let progress = store.progress(for: challenge.id)
        #expect(progress?.attempts == 2)
        #expect(progress?.status == .completed)
        #expect(progress?.completedAt == date)
    }

    @Test("Conserva la fecha de la primera vez que se completó")
    func keepsFirstCompletionDate() {
        store.record(Fixtures.report(.passed), for: challenge, now: Date(timeIntervalSince1970: 1))
        store.record(Fixtures.report(.passed), for: challenge, now: Date(timeIntervalSince1970: 2))
        store.record(Fixtures.report(.testsFailed), for: challenge, now: Date(timeIntervalSince1970: 3))
        let progress = store.progress(for: challenge.id)
        #expect(progress?.completedAt == Date(timeIntervalSince1970: 1))
        #expect(progress?.status == .completed)
    }

    @Test("Los fallos del entorno no suman intentos")
    func ignoresInfrastructureErrors() {
        store.record(Fixtures.report(.toolchainUnavailable("sin swift")), for: challenge)
        #expect(store.progress(for: challenge.id)?.attempts == 0)
    }

    @Test("Guarda y restablece el código")
    func savesAndResetsCode() {
        store.saveCode("let x = 1", for: challenge)
        #expect(store.progress(for: challenge.id)?.code == "let x = 1")
        store.resetCode(for: challenge)
        #expect(store.progress(for: challenge.id)?.code == challenge.starterCode)
    }

    @Test("No revela más pistas de las que existen")
    func revealsHints() {
        for _ in 0..<5 { store.revealNextHint(for: challenge) }
        #expect(store.progress(for: challenge.id)?.revealedHints == challenge.hints.count)
    }

    @Test("Borra todo el progreso")
    func deletesAll() {
        store.startIfNeeded(challenge)
        store.deleteAll()
        #expect(store.allProgress().isEmpty)
    }
}

@Suite("Esquema de progreso")
struct ProgressSchemaTests {
    @Test("El contenedor se crea con el esquema versionado")
    func createsVersionedContainer() {
        let result = ProgressContainerFactory.make(inMemory: true)
        #expect(!result.isTemporary)
        #expect(result.container.schema.entities.map(\.name) == ["ChallengeProgress"])
    }
}
