import Foundation
import FoundationModels

/// Mentor que usa el modelo de Apple Intelligence en el propio Mac.
/// No necesita cuenta ni red y el código no sale del dispositivo.
nonisolated struct AppleIntelligenceMentor: MentorProvider {
    let displayName = "Apple Intelligence"

    /// Instrucciones del sistema, compartidas con el resto de proveedores (`MentorPrompt`).
    static var instructions: String { MentorPrompt.instructions }

    func availability() -> MentorAvailability {
        switch SystemLanguageModel.default.availability {
        case .available:
            return .available
        case .unavailable(.deviceNotEligible):
            return .unavailable(reason: String(localized: "Este Mac no es compatible con Apple Intelligence.",
                                               comment: "Mentor unavailable: this Mac does not support Apple Intelligence"))
        case .unavailable(.appleIntelligenceNotEnabled):
            return .unavailable(reason: String(localized: "Activa Apple Intelligence en Ajustes del Sistema para usar el mentor.",
                                               comment: "Mentor unavailable: Apple Intelligence is turned off in System Settings"))
        case .unavailable(.modelNotReady):
            return .unavailable(reason: String(localized: "El modelo de Apple Intelligence se está preparando. Inténtalo más tarde.",
                                               comment: "Mentor unavailable: the on-device model is still downloading or preparing"))
        case .unavailable:
            return .unavailable(reason: String(localized: "Apple Intelligence no está disponible en este momento.",
                                               comment: "Mentor unavailable for another reason"))
        }
    }

    @concurrent
    func review(_ request: MentorRequest) async throws -> MentorReview {
        if case .unavailable(let reason) = availability() {
            throw MentorError.unavailable(reason)
        }
        let session = LanguageModelSession(instructions: Self.instructions)
        do {
            let response = try await session.respond(
                to: Self.prompt(for: request),
                generating: GeneratedReview.self
            )
            let content = response.content
            return MentorReview(
                verdict: content.verdict,
                strengths: content.strengths,
                improvement: content.improvement,
                edgeCase: content.edgeCase,
                reflectionQuestion: content.reflectionQuestion,
                providerName: displayName
            )
        } catch is CancellationError {
            // La cancelación no es un fallo del mentor: se propaga tal cual.
            throw CancellationError()
        } catch {
            if Task.isCancelled { throw CancellationError() }
            throw MentorError.generationFailed(error.localizedDescription)
        }
    }

    /// Prompt con delimitadores claros entre secciones de datos (`MentorPrompt`).
    static func prompt(for request: MentorRequest) -> String {
        MentorPrompt.prompt(for: request)
    }
}

@Generable(description: "Revisión breve de un ejercicio de Swift")
nonisolated struct GeneratedReview {
    @Guide(description: "Valoración orientativa en una frase corta, en el idioma indicado en las instrucciones")
    var verdict: String

    @Guide(description: "Aciertos concretos del código", .count(1...3))
    var strengths: [String]

    @Guide(description: "Una propuesta de mejora concreta sin escribir la solución completa")
    var improvement: String

    @Guide(description: "Un caso límite que el estudiante debería considerar")
    var edgeCase: String

    @Guide(description: "Una pregunta para que el estudiante reflexione")
    var reflectionQuestion: String
}
