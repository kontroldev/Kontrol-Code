import Foundation
import Testing
@testable import KontrolCode

/// Ejecutor que avisa al empezar y no termina hasta que se abre la compuerta.
nonisolated struct GatedRunner: ChallengeRunning {
    let started: AsyncStream<Void>.Continuation
    let gate: AsyncStream<Void>
    let outcome: RunOutcome

    func run(challenge: Challenge, code: String) async -> RunReport {
        started.yield()
        for await _ in gate {}
        return RunReport(outcome: outcome, tests: [], diagnostics: [], log: "", duration: .zero)
    }
}

nonisolated struct StubMentor: MentorProvider {
    let displayName = "Stub"
    func availability() -> MentorAvailability { .available }
    func review(_ request: MentorRequest) async throws -> MentorReview {
        MentorReview(verdict: "", strengths: [], improvement: "", edgeCase: "", reflectionQuestion: "", providerName: displayName)
    }
}

@Suite("Estado global de la app")
@MainActor
struct AppModelTests {
    let challenge: Challenge

    init() throws {
        challenge = try Fixtures.challenge()
    }

    private func makeModel(runner: any ChallengeRunning) -> AppModel {
        let challenge = challenge
        return AppModel(runner: runner, mentor: StubMentor(), catalogLoader: {
            try ChallengeCatalog(challenges: [challenge])
        })
    }

    @Test("Solo permite una ejecución a la vez y guarda el último resultado", .timeLimit(.minutes(1)))
    func singleRunAtATime() async {
        let (startedStream, started) = AsyncStream<Void>.makeStream()
        let (gate, opener) = AsyncStream<Void>.makeStream()
        let model = makeModel(runner: GatedRunner(started: started, gate: gate, outcome: .passed))

        let first = Task { await model.run(challenge, code: "primero") }
        for await _ in startedStream { break }

        #expect(model.isRunning)
        #expect(model.runningChallengeID == challenge.id)
        #expect(await model.run(challenge, code: "segundo") == nil)

        opener.finish()
        let report = await first.value
        #expect(report?.outcome == .passed)
        #expect(!model.isRunning)
        #expect(model.lastRun(for: challenge.id)?.code == "primero")
    }

    @Test("Un toolchain no disponible actualiza el estado mostrado", .timeLimit(.minutes(1)))
    func toolchainUnavailableUpdatesStatus() async {
        let (_, started) = AsyncStream<Void>.makeStream()
        let (gate, opener) = AsyncStream<Void>.makeStream()
        opener.finish()
        let model = makeModel(runner: GatedRunner(started: started, gate: gate, outcome: .toolchainUnavailable("sin swift")))

        _ = await model.run(challenge, code: "x")
        #expect(model.toolchainStatus == .unavailable("sin swift"))
    }

    @Test("Ejecuta los guardados pendientes una sola vez")
    func flushesPendingSaves() {
        let model = makeModel(runner: UITestingRunner())
        var saves = 0
        model.setPendingSave(for: "a") { saves += 1 }
        model.setPendingSave(for: "b") { saves += 1 }
        model.removePendingSave(for: "b")

        model.flushPendingSaves()
        model.flushPendingSaves()
        #expect(saves == 1)
    }

    @Test("Informa del error si el catálogo no carga")
    func catalogError() {
        let model = AppModel(runner: UITestingRunner(), mentor: StubMentor(), catalogLoader: {
            throw ChallengeCatalogError.empty
        })
        #expect(model.catalog == nil)
        #expect(model.catalogError == ChallengeCatalogError.empty.description)
    }
}
