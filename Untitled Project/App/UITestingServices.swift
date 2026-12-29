#if DEBUG
import Foundation

/// Ejecutor simulado para los tests de interfaz: deterministas y sin depender del toolchain.
/// Solo existe en compilaciones Debug.
nonisolated struct UITestingRunner: ChallengeRunning {
    func run(challenge: Challenge, code: String) async -> RunReport {
        let passes = code != challenge.starterCode
        let tests = [
            TestCaseResult(id: "a", name: "Caso principal", status: passes ? .passed : .failed,
                           messages: passes ? [] : ["Expectation failed"]),
            TestCaseResult(id: "b", name: "Caso límite", status: .passed, messages: []),
        ]
        return RunReport(outcome: passes ? .passed : .testsFailed, tests: tests, diagnostics: [],
                         log: "", duration: .milliseconds(10))
    }
}

nonisolated struct UITestingMentor: MentorProvider {
    let displayName = "Mentor de prueba"

    func availability() -> MentorAvailability { .available }

    func review(_ request: MentorRequest) async throws -> MentorReview {
        MentorReview(verdict: "Código claro y correcto", strengths: ["Usa funciones estándar"],
                     improvement: "Documenta el orden del resultado.", edgeCase: "Un array vacío.",
                     reflectionQuestion: "¿Cambiaría algo con un array muy grande?", providerName: displayName)
    }
}
#endif
