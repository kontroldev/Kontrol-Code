import Foundation
import OSLog
import Security
import Synchronization

/// Guarda las claves de API / tokens de los proveedores externos.
nonisolated protocol CredentialStore: Sendable {
    func secret(for kind: MentorProviderKind) -> String?
    /// Guarda la clave; `nil` o vacío la elimina.
    func setSecret(_ secret: String?, for kind: MentorProviderKind) throws
}

nonisolated struct CredentialStoreError: Error, CustomStringConvertible {
    let status: OSStatus

    var description: String {
        let detail = SecCopyErrorMessageString(status, nil) as String? ?? "\(status)"
        return String(localized: "No se pudo guardar la clave en el Llavero: \(detail)",
                      comment: "Error saving an API key to the macOS Keychain. The variable is the system error message.")
    }
}

/// Claves guardadas en el Llavero de macOS como contraseñas genéricas, una por proveedor.
/// Nunca se escriben en preferencias, ficheros ni registros.
nonisolated struct KeychainCredentialStore: CredentialStore {
    var service = (Bundle.main.bundleIdentifier ?? "KontrolCode") + ".mentor"

    func secret(for kind: MentorProviderKind) -> String? {
        var query = baseQuery(for: kind)
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne
        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        let data = item as? Data
        let value = data.flatMap { String(data: $0, encoding: .utf8) }
        // Solo estado y booleanos: nunca el valor.
        if status != errSecSuccess && status != errSecItemNotFound {
            MentorDiagnostics.keychain.error(
                "read kind=\(kind.rawValue, privacy: .public) status=\(status, privacy: .public) (\(Self.message(for: status), privacy: .public))")
        } else {
            MentorDiagnostics.keychain.debug(
                "read kind=\(kind.rawValue, privacy: .public) status=\(status, privacy: .public) hasData=\(data != nil, privacy: .public) decodedUTF8=\(value != nil, privacy: .public) empty=\(value?.isEmpty ?? true, privacy: .public)")
        }
        guard status == errSecSuccess else { return nil }
        return value
    }

    func setSecret(_ secret: String?, for kind: MentorProviderKind) throws {
        let trimmed = secret?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let query = baseQuery(for: kind)
        guard !trimmed.isEmpty else {
            let status = SecItemDelete(query as CFDictionary)
            log(operation: "delete", kind: kind, status: status)
            guard status == errSecSuccess || status == errSecItemNotFound else {
                throw CredentialStoreError(status: status)
            }
            return
        }
        let data = Data(trimmed.utf8)
        let updateStatus = SecItemUpdate(query as CFDictionary, [kSecValueData as String: data] as CFDictionary)
        log(operation: "update", kind: kind, status: updateStatus)
        if updateStatus == errSecItemNotFound {
            var attributes = query
            attributes[kSecValueData as String] = data
            attributes[kSecAttrAccessible as String] = kSecAttrAccessibleWhenUnlocked
            attributes[kSecAttrLabel as String] = "Kontrol Code – \(kind.displayName)"
            let addStatus = SecItemAdd(attributes as CFDictionary, nil)
            log(operation: "add", kind: kind, status: addStatus)
            guard addStatus == errSecSuccess else { throw CredentialStoreError(status: addStatus) }
        } else if updateStatus != errSecSuccess {
            throw CredentialStoreError(status: updateStatus)
        }
    }

    private func log(operation: String, kind: MentorProviderKind, status: OSStatus) {
        let ok = status == errSecSuccess || (operation != "add" && status == errSecItemNotFound)
        if ok {
            MentorDiagnostics.keychain.info(
                "\(operation, privacy: .public) kind=\(kind.rawValue, privacy: .public) status=\(status, privacy: .public)")
        } else {
            MentorDiagnostics.keychain.error(
                "\(operation, privacy: .public) kind=\(kind.rawValue, privacy: .public) status=\(status, privacy: .public) (\(Self.message(for: status), privacy: .public))")
        }
    }

    private static func message(for status: OSStatus) -> String {
        SecCopyErrorMessageString(status, nil) as String? ?? "?"
    }

    private func baseQuery(for kind: MentorProviderKind) -> [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: kind.rawValue,
        ]
    }
}

/// Almacén en memoria para tests de interfaz y unitarios.
nonisolated final class InMemoryCredentialStore: CredentialStore {
    private let secrets = Mutex<[MentorProviderKind: String]>([:])

    init(_ initial: [MentorProviderKind: String] = [:]) {
        secrets.withLock { $0 = initial }
    }

    func secret(for kind: MentorProviderKind) -> String? {
        secrets.withLock { $0[kind] }
    }

    func setSecret(_ secret: String?, for kind: MentorProviderKind) throws {
        let trimmed = secret?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        secrets.withLock { $0[kind] = trimmed.isEmpty ? nil : trimmed }
    }
}
