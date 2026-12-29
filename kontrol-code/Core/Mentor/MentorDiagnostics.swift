import OSLog

/// Registro de diagnóstico del mentor y del inicio de sesión con GitHub.
///
/// Regla: **nunca** se registran tokens, claves, códigos de usuario ni contenido del alumno.
/// Solo etapas, códigos HTTP, códigos de error de GitHub, `OSStatus` del Llavero y booleanos.
///
/// Para verlo: Consola.app filtrando por el subsistema, o en Terminal:
/// `log stream --level debug --predicate 'subsystem == "com.kontroldev.KontrolCode"'`
nonisolated enum MentorDiagnostics {
    static let subsystem = "com.kontroldev.KontrolCode"
    static let githubLogin = Logger(subsystem: subsystem, category: "github-login")
    static let keychain = Logger(subsystem: subsystem, category: "keychain")
    static let mentor = Logger(subsystem: subsystem, category: "mentor")
}
