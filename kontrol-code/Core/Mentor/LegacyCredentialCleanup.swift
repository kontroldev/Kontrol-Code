import Foundation
import OSLog
import Security

/// Borra del Llavero las claves y tokens de los proveedores retirados (OpenAI, Anthropic y
/// GitHub Models). La app actual no guarda ninguna clave: los dos mentores se ejecutan en el Mac.
nonisolated enum LegacyCredentialCleanup {
    /// Servicio con el que las versiones anteriores guardaban las claves.
    static let service = (Bundle.main.bundleIdentifier ?? "KontrolCode") + ".mentor"

    static func run() {
        for account in MentorProviderKind.legacyRawValues {
            let query: [String: Any] = [
                kSecClass as String: kSecClassGenericPassword,
                kSecAttrService as String: service,
                kSecAttrAccount as String: account,
            ]
            let status = SecItemDelete(query as CFDictionary)
            if status == errSecSuccess {
                MentorDiagnostics.keychain.info("legacy delete account=\(account, privacy: .public)")
            } else if status != errSecItemNotFound {
                let message = SecCopyErrorMessageString(status, nil) as String? ?? "?"
                MentorDiagnostics.keychain.error(
                    "legacy delete account=\(account, privacy: .public) status=\(status, privacy: .public) (\(message, privacy: .public))")
            }
        }
    }
}
