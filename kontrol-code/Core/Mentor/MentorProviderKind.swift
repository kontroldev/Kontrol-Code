import Foundation

/// Proveedores de mentoría disponibles. El valor en bruto se guarda en las preferencias.
///
/// Los dos se ejecutan en el Mac del alumno y son gratuitos: Kontrol Code es una herramienta
/// de aprendizaje y no debe obligar a pagar una API para completar la formación.
nonisolated enum MentorProviderKind: String, CaseIterable, Identifiable, Sendable {
    case appleIntelligence
    /// Servidor local compatible con la API de OpenAI (LM Studio, Ollama…).
    case localModel

    /// Proveedores que existieron en versiones anteriores: ChatGPT (OpenAI) y Claude (Anthropic),
    /// retirados porque obligaban a pagar la API, y GitHub Models, que GitHub cerró el 30-07-2026.
    /// Se usan solo para limpiar sus preferencias y claves del Llavero.
    static let legacyRawValues = ["openAI", "anthropic", "githubModels"]

    var id: String { rawValue }

    /// Nombre del proveedor tal como se muestra al alumno.
    var displayName: String {
        switch self {
        case .appleIntelligence: "Apple Intelligence"
        case .localModel: String(localized: "Modelo local (LM Studio, Ollama)",
                                 comment: "Name of the local AI model provider. LM Studio and Ollama are app names.")
        }
    }
}
