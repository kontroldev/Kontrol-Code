import Foundation

/// Datos mínimos que recibe el mentor (Product Discovery, p.5 "Lo que el mentor recibe"):
/// enunciado, código del intento, resultados de tests y rúbrica. Nada más.
nonisolated struct MentorRequest: Sendable, Equatable {
    var challengeTitle: String
    var statement: String
    var code: String
    var testSummary: [String]
    var allTestsPassed: Bool
    var rubric: [String]
}

/// Revisión estructurada: aciertos, propuesta de mejora, caso límite y pregunta de reflexión.
nonisolated struct MentorReview: Sendable, Equatable {
    var verdict: String
    var strengths: [String]
    var improvement: String
    var edgeCase: String
    var reflectionQuestion: String
    var providerName: String
}

nonisolated enum MentorAvailability: Sendable, Equatable {
    case available
    case unavailable(reason: String)
}

nonisolated enum MentorError: Error, Equatable, Sendable, CustomStringConvertible {
    case unavailable(String)
    case generationFailed(String)

    var description: String {
        switch self {
        case .unavailable(let reason): reason
        case .generationFailed(let detail):
            String(localized: "El mentor no pudo generar la revisión: \(detail)",
                   comment: "Error shown when the AI mentor fails. The variable is the underlying system error message.")
        }
    }
}

/// Proveedor de mentoría. Permite añadir otros proveedores (ChatGPT, Copilot, API propia…)
/// en fases posteriores sin tocar la interfaz.
nonisolated protocol MentorProvider: Sendable {
    var displayName: String { get }
    func availability() -> MentorAvailability
    func review(_ request: MentorRequest) async throws -> MentorReview
}

/// Construye la petición al mentor aplicando las reglas de privacidad.
nonisolated enum MentorRequestBuilder {
    /// Límite de caracteres de código enviados, para no exceder el contexto del modelo.
    static let maxCodeLength = 6_000

    static func make(challenge: Challenge, code: String, report: RunReport) -> MentorRequest {
        let sanitizer = OutputSanitizer(workspace: nil)
        let trimmedCode = code.count > maxCodeLength
            ? String(code.prefix(maxCodeLength)) + "\n// [código recortado]"
            : code

        var summary = report.tests.map { test in
            let mark = test.status == .passed ? "✓" : "✗"
            let detail = test.messages.first.map { " — \($0)" } ?? ""
            return sanitizer.sanitize("\(mark) \(test.name)\(detail)")
        }
        if report.outcome == .compilationFailed {
            summary = report.diagnostics.filter { $0.severity == .error }.map {
                sanitizer.sanitize("Error de compilación (línea \($0.line)): \($0.message)")
            }
        }

        return MentorRequest(
            challengeTitle: challenge.title,
            statement: challenge.statement,
            code: sanitizer.sanitize(trimmedCode),
            testSummary: summary,
            allTestsPassed: report.outcome == .passed,
            rubric: challenge.rubric
        )
    }
}
