import Foundation

/// Claves de preferencias del mentor.
enum MentorPreferences {
    /// Consentimiento: el mentor solo se usa si está activado.
    /// (Conserva el nombre original para no perder la preferencia de quien ya lo activó.)
    static let enabledKey = "mentor.appleIntelligence.enabled"
    /// Proveedor elegido (`MentorProviderKind.rawValue`).
    static let providerKey = "mentor.provider"
    /// Usuario de GitHub conectado con "Iniciar sesión con GitHub" (no es un secreto).
    static let githubLoginKey = "mentor.githubModels.login"

    /// Modelo elegido para un proveedor externo.
    static func modelKey(for kind: MentorProviderKind) -> String {
        "mentor.\(kind.rawValue).model"
    }

    static func selectedProvider(in defaults: UserDefaults = .standard) -> MentorProviderKind {
        defaults.string(forKey: providerKey).flatMap(MentorProviderKind.init(rawValue:)) ?? .appleIntelligence
    }

    /// Modelo configurado o, si está vacío, el modelo por defecto del proveedor.
    static func model(for kind: MentorProviderKind, in defaults: UserDefaults = .standard) -> String {
        let stored = defaults.string(forKey: modelKey(for: kind))?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return stored.isEmpty ? kind.defaultModel : stored
    }
}
