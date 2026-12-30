import Foundation

/// Claves de preferencias del mentor.
enum MentorPreferences {
    /// Consentimiento: el mentor solo se usa si está activado.
    /// (Conserva el nombre original para no perder la preferencia de quien ya lo activó.)
    static let enabledKey = "mentor.appleIntelligence.enabled"
    /// Proveedor elegido (`MentorProviderKind.rawValue`).
    static let providerKey = "mentor.provider"
    /// Modelo elegido en el servidor local.
    static let localModelKey = "mentor.localModel.model"
    /// URL base del servidor local (LM Studio, Ollama…).
    static let localBaseURLKey = "mentor.localModel.baseURL"

    /// Servidor por defecto: LM Studio. `localhost` y no `127.0.0.1`, porque App Transport Security
    /// bloquea las conexiones HTTP a direcciones IP sin una excepción.
    static let defaultLocalBaseURL = "http://localhost:1234/v1"

    static func selectedProvider(in defaults: UserDefaults = .standard) -> MentorProviderKind {
        defaults.string(forKey: providerKey).flatMap(MentorProviderKind.init(rawValue:)) ?? .appleIntelligence
    }

    /// Modelo local configurado (vacío si el alumno aún no ha elegido uno).
    static func localModel(in defaults: UserDefaults = .standard) -> String {
        defaults.string(forKey: localModelKey)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
    }

    /// URL base del servidor local configurada o, si está vacía, la de por defecto.
    static func localBaseURL(in defaults: UserDefaults = .standard) -> String {
        let stored = defaults.string(forKey: localBaseURLKey)?
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return stored.isEmpty ? defaultLocalBaseURL : stored
    }

    /// Limpia las preferencias de proveedores retirados (OpenAI, Anthropic y GitHub Models).
    /// Si uno de ellos era el mentor activo, el mentor se desactiva: el alumno elige de nuevo en Ajustes.
    static func removeLegacyProviders(in defaults: UserDefaults = .standard) {
        if let provider = defaults.string(forKey: providerKey),
           MentorProviderKind.legacyRawValues.contains(provider) {
            defaults.set(MentorProviderKind.appleIntelligence.rawValue, forKey: providerKey)
            defaults.set(false, forKey: enabledKey)
        }
        for rawValue in MentorProviderKind.legacyRawValues {
            defaults.removeObject(forKey: "mentor.\(rawValue).model")
        }
        // Usuario de GitHub mostrado tras "Iniciar sesión con GitHub".
        defaults.removeObject(forKey: "mentor.githubModels.login")
    }
}
