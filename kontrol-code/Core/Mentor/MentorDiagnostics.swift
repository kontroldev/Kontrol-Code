import OSLog

/// Registro de diagnóstico del mentor.
///
/// Regla: **nunca** se registra contenido del alumno ni texto generado por el modelo.
/// Solo etapas, códigos HTTP, longitudes, `OSStatus` del Llavero y booleanos.
///
/// Para verlo: Consola.app filtrando por el subsistema, o en Terminal (en zsh, `log` a secas es
/// un comando interno distinto, por eso se usa la ruta completa):
/// `/usr/bin/log stream --level debug --predicate 'subsystem == "com.kontroldev.KontrolCode"'`
nonisolated enum MentorDiagnostics {
    static let subsystem = "com.kontroldev.KontrolCode"
    static let keychain = Logger(subsystem: subsystem, category: "keychain")
    static let mentor = Logger(subsystem: subsystem, category: "mentor")
}
