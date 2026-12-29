import Foundation

/// Limpia la salida del toolchain antes de mostrarla o enviarla al mentor:
/// elimina códigos de color ANSI y sustituye rutas absolutas (privacidad, Discovery p.5).
nonisolated struct OutputSanitizer: Sendable {
    /// Rutas que se sustituyen por su marcador, de la más específica a la más general.
    private let replacements: [(path: String, placeholder: String)]

    init(workspace: URL?, homeDirectory: URL? = FileManager.default.homeDirectoryForCurrentUser) {
        var items: [(String, String)] = []
        if let workspace {
            let path = workspace.standardizedFileURL.path(percentEncoded: false)
            let trimmed = path.hasSuffix("/") ? String(path.dropLast()) : path
            items.append(("/private" + trimmed, "<reto>"))
            items.append((trimmed, "<reto>"))
        }
        if let homeDirectory {
            let path = homeDirectory.standardizedFileURL.path(percentEncoded: false)
            let trimmed = path.hasSuffix("/") ? String(path.dropLast()) : path
            items.append((trimmed, "~"))
        }
        replacements = items
    }

    func sanitize(_ text: String) -> String {
        var result = Self.stripANSI(text)
        for (path, placeholder) in replacements where !path.isEmpty {
            result = result.replacingOccurrences(of: path, with: placeholder)
        }
        // Cualquier otra ruta de usuario que quede (/Users/nombre/...) se anonimiza.
        result = result.replacing(/\/Users\/[^\/\s]+/, with: "~")
        return result
    }

    static func stripANSI(_ text: String) -> String {
        text.replacing(/\u{1B}\[[0-9;]*[A-Za-z]/, with: "")
    }
}
