import Foundation

/// Resultado de un test individual de Swift Testing.
nonisolated struct TestCaseResult: Identifiable, Sendable, Equatable {
    enum Status: String, Sendable, Equatable {
        case passed
        case failed
        case skipped
        /// El test empezó pero no terminó (fallo en tiempo de ejecución o timeout).
        case notFinished
    }

    var id: String
    var name: String
    var status: Status
    /// Mensajes de fallo ya saneados (sin rutas absolutas).
    var messages: [String]
}

/// Diagnóstico del compilador, con el nombre de archivo y no su ruta.
nonisolated struct CompilerDiagnostic: Sendable, Equatable, Hashable {
    enum Severity: String, Sendable { case error, warning }
    enum Source: String, Sendable {
        /// Código del alumno.
        case solution
        /// Tests del reto: suele indicar que no se respeta la firma pedida.
        case tests
        case other
    }

    var source: Source
    var line: Int
    var column: Int
    var severity: Severity
    var message: String
}

/// Clasificación final de una ejecución (Product Discovery, p.4: separar errores de
/// compilación, tests fallidos y timeout).
nonisolated enum RunOutcome: Sendable, Equatable {
    case passed
    case testsFailed
    case compilationFailed
    case crashed
    case timedOut
    case toolchainUnavailable(String)
    case infrastructureError(String)
}

nonisolated struct RunReport: Sendable, Equatable {
    var outcome: RunOutcome
    var tests: [TestCaseResult]
    var diagnostics: [CompilerDiagnostic]
    /// Fragmento saneado de la salida, útil cuando no hay diagnósticos estructurados.
    var log: String
    var duration: Duration

    var passedCount: Int { tests.count { $0.status == .passed } }
    var totalCount: Int { tests.count }

    /// Texto corto como "3 / 3 OK" o "1 / 3".
    var scoreText: String {
        outcome == .passed ? "\(passedCount) / \(totalCount) OK" : "\(passedCount) / \(totalCount)"
    }

    var headline: String {
        switch outcome {
        case .passed: "\(passedCount)/\(totalCount) tests correctos"
        case .testsFailed: "\(totalCount - passedCount) de \(totalCount) tests fallan"
        case .compilationFailed: "El código no compila"
        case .crashed: "La ejecución se detuvo por un error en tiempo de ejecución"
        case .timedOut: "Se superó el tiempo máximo de ejecución"
        case .toolchainUnavailable: "No se encontró un toolchain de Swift compatible"
        case .infrastructureError: "No se pudo ejecutar el reto"
        }
    }
}
