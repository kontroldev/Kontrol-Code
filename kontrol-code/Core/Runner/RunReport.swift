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
    /// El código escribió demasiada salida (p. ej. un `print` dentro de un bucle infinito).
    case outputLimitExceeded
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
        outcome == .passed
            ? String(localized: "\(passedCount) / \(totalCount) OK",
                     comment: "Score when every test passes. The first variable is passing tests; the second is the total.")
            : "\(passedCount) / \(totalCount)"
    }

    var headline: String {
        switch outcome {
        case .passed:
            String(localized: "\(passedCount)/\(totalCount) tests correctos",
                   comment: "Run result headline. The first variable is the number of passing tests; the second is the total number of tests.")
        case .testsFailed:
            String(localized: "\(totalCount - passedCount) de \(totalCount) tests fallan",
                   comment: "Run result headline. The first variable is the number of failing tests; the second is the total number of tests.")
        case .compilationFailed:
            String(localized: "El código no compila", comment: "Run result headline when the learner's code does not compile")
        case .crashed:
            String(localized: "La ejecución se detuvo por un error en tiempo de ejecución", comment: "Run result headline when the program crashed")
        case .timedOut:
            String(localized: "Se superó el tiempo máximo de ejecución", comment: "Run result headline when the tests took too long")
        case .outputLimitExceeded:
            String(localized: "La ejecución se detuvo por escribir demasiada salida", comment: "Run result headline when the program printed too much output")
        case .toolchainUnavailable:
            String(localized: "No se encontró un toolchain de Swift compatible", comment: "Run result headline when no usable Swift toolchain is installed")
        case .infrastructureError:
            String(localized: "No se pudo ejecutar el reto", comment: "Run result headline when the challenge could not be run for an internal reason")
        }
    }
}
