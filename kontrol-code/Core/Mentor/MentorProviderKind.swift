import Foundation

/// Proveedores de mentoría disponibles. El valor en bruto se guarda en las preferencias.
nonisolated enum MentorProviderKind: String, CaseIterable, Identifiable, Sendable {
    case appleIntelligence
    case openAI
    case anthropic
    case githubModels

    /// Formato de la API remota. `nil` para el modelo en el dispositivo.
    enum RemoteAPI: Sendable {
        /// `POST /v1/messages` de Anthropic.
        case anthropicMessages
        /// `POST …/chat/completions` compatible con OpenAI (OpenAI y GitHub Models).
        case chatCompletions
    }

    var id: String { rawValue }

    /// Nombre del proveedor tal como se muestra al alumno (son nombres propios: no se traducen).
    var displayName: String {
        switch self {
        case .appleIntelligence: "Apple Intelligence"
        case .openAI: "ChatGPT (OpenAI)"
        case .anthropic: "Claude (Anthropic)"
        case .githubModels: "GitHub Models"
        }
    }

    /// Empresa que recibe los datos cuando se pide una revisión.
    var vendorName: String {
        switch self {
        case .appleIntelligence: "Apple"
        case .openAI: "OpenAI"
        case .anthropic: "Anthropic"
        case .githubModels: "GitHub"
        }
    }

    var remoteAPI: RemoteAPI? {
        switch self {
        case .appleIntelligence: nil
        case .openAI, .githubModels: .chatCompletions
        case .anthropic: .anthropicMessages
        }
    }

    var isRemote: Bool { remoteAPI != nil }

    var endpoint: URL? {
        switch self {
        case .appleIntelligence: nil
        case .openAI: URL(string: "https://api.openai.com/v1/chat/completions")
        case .anthropic: URL(string: "https://api.anthropic.com/v1/messages")
        case .githubModels: URL(string: "https://models.github.ai/inference/chat/completions")
        }
    }

    /// Modelo por defecto; el alumno puede cambiarlo en Ajustes.
    var defaultModel: String {
        switch self {
        case .appleIntelligence: ""
        case .openAI: "gpt-5"
        case .anthropic: "claude-opus-5-5"
        case .githubModels: "openai/gpt-4.1"
        }
    }

    /// Página oficial donde el alumno crea su clave o token.
    var credentialHelpURL: URL? {
        switch self {
        case .appleIntelligence: nil
        case .openAI: URL(string: "https://platform.openai.com/api-keys")
        case .anthropic: URL(string: "https://platform.claude.com/settings/keys")
        case .githubModels: URL(string: "https://github.com/settings/personal-access-tokens/new")
        }
    }
}
