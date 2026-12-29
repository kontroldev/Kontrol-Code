import Foundation

/// Abstracción del ejecutor para la capa de presentación y para tests.
nonisolated protocol ChallengeRunning: Sendable {
    func run(challenge: Challenge, code: String) async -> RunReport
}

/// Decide el resultado de una ejecución a partir de los datos brutos. Es una función pura
/// para poder probar todas las combinaciones sin lanzar el compilador.
nonisolated enum RunClassifier {
    static func outcome(build: ProcessResult, test: ProcessResult?, parsed: ParsedTestRun?) -> RunOutcome {
        if build.timedOut { return .timedOut }
        if build.outputLimitExceeded { return .outputLimitExceeded }
        if build.exitCode != 0 { return .compilationFailed }
        guard let test, let parsed else { return .infrastructureError(String(localized: "No se ejecutaron los tests.", comment: "Error detail: the tests did not run")) }
        if test.timedOut { return .timedOut }
        if test.outputLimitExceeded { return .outputLimitExceeded }
        if parsed.tests.contains(where: { $0.status == .failed }) && parsed.runCompleted {
            return .testsFailed
        }
        if !parsed.runCompleted { return .crashed }
        if parsed.tests.isEmpty { return .infrastructureError(String(localized: "El reto no contiene tests ejecutables.", comment: "Error detail: the challenge has no runnable tests")) }
        if parsed.tests.allSatisfy({ $0.status == .passed }) { return .passed }
        return .testsFailed
    }
}

/// Compila y ejecuta los tests de un reto con el toolchain local.
///
/// Modelo de amenazas (ver docs/SECURITY.md): el código que se ejecuta lo escribe el propio
/// alumno, igual que en Xcode. El ejecutor limita el tiempo, usa un directorio propio,
/// un entorno mínimo (sin variables con credenciales) y termina todo el árbol de procesos.
/// No impide el acceso a red ni a archivos: eso requiere una VM y queda como trabajo futuro.
nonisolated struct ChallengeRunner: ChallengeRunning {
    var executor: any ProcessExecuting = POSIXProcessExecutor()
    var workspaceRoot: URL
    var buildTimeout: Duration = .seconds(240)
    var testTimeout: Duration = .seconds(15)
    var homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser

    /// Entorno mínimo para los procesos hijos: no se heredan tokens ni claves del usuario.
    var environment: [String: String] { Self.childEnvironment(homeDirectory: homeDirectory) }

    static func childEnvironment(
        homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser,
        parentEnvironment: [String: String] = ProcessInfo.processInfo.environment
    ) -> [String: String] {
        var env = [
            "PATH": "/usr/bin:/bin:/usr/sbin:/sbin",
            "HOME": homeDirectory.path(percentEncoded: false),
            "TMPDIR": FileManager.default.temporaryDirectory.path(percentEncoded: false),
            "LANG": "en_US.UTF-8",
            "NO_COLOR": "1",
        ]
        if let developerDir = parentEnvironment["DEVELOPER_DIR"] {
            env["DEVELOPER_DIR"] = developerDir
        }
        return env
    }

    static func defaultWorkspaceRoot() -> URL {
        URL.cachesDirectory.appending(path: "KontrolCode/Workspaces", directoryHint: .isDirectory)
    }

    /// Tamaño máximo del flujo de eventos de Swift Testing que se interpreta.
    static let maxEventsBytes = 4 * 1024 * 1024

    /// Compartida por todas las instancias: protege cada directorio de trabajo.
    private static let workspaceQueue = KeyedSerialQueue()

    func run(challenge: Challenge, code: String) async -> RunReport {
        let workspace = ChallengeWorkspace(root: workspaceRoot, challengeID: challenge.id)
        let key = workspace.directory.standardizedFileURL.path(percentEncoded: false)
        return await Self.workspaceQueue.run(key: key) {
            await self.runExclusively(challenge: challenge, code: code, workspace: workspace)
        }
    }

    @concurrent
    private func runExclusively(challenge: Challenge, code: String, workspace: ChallengeWorkspace) async -> RunReport {
        let start = ContinuousClock.now
        let sanitizer = OutputSanitizer(workspace: workspace.directory, homeDirectory: homeDirectory)

        func report(_ outcome: RunOutcome, tests: [TestCaseResult] = [], diagnostics: [CompilerDiagnostic] = [],
                    log: String = "") -> RunReport {
            RunReport(outcome: outcome, tests: tests, diagnostics: diagnostics,
                      log: String(sanitizer.sanitize(log).suffix(4_000)),
                      duration: ContinuousClock.now - start)
        }

        let toolchain: Toolchain
        do {
            toolchain = try await ToolchainLocator(executor: executor, environment: environment,
                                                   homeDirectory: homeDirectory).locate()
        } catch let error as ToolchainError {
            return report(.toolchainUnavailable(error.description))
        } catch {
            return report(.toolchainUnavailable(error.localizedDescription))
        }

        do {
            try workspace.prepare(code: code, tests: challenge.testCode)

            let build = try await executor.run(
                executable: toolchain.swiftExecutable,
                arguments: ["build", "--build-tests", "--disable-xctest"],
                workingDirectory: workspace.directory,
                environment: environment,
                timeout: buildTimeout
            )
            if build.exitCode != 0 || build.timedOut || build.outputLimitExceeded {
                let diagnostics = DiagnosticsParser.parse(build.output).map {
                    var diagnostic = $0
                    diagnostic.message = sanitizer.sanitize(diagnostic.message)
                    return diagnostic
                }
                return report(RunClassifier.outcome(build: build, test: nil, parsed: nil),
                              diagnostics: diagnostics, log: build.output)
            }

            let test = try await executor.run(
                executable: toolchain.swiftExecutable,
                arguments: [
                    "test", "--skip-build", "--disable-xctest",
                    "--event-stream-output-path", workspace.eventsFile.path(percentEncoded: false),
                    "--event-stream-version", "0",
                ],
                workingDirectory: workspace.directory,
                environment: environment,
                timeout: testTimeout
            )
            // Lectura acotada: el flujo de eventos también lo genera el código del alumno.
            let eventsData = POSIXProcessExecutor.readPrefix(of: workspace.eventsFile, maxBytes: Self.maxEventsBytes)
            let events = String(decoding: eventsData, as: UTF8.self)
            let parsed = TestEventStreamParser.parse(events, sanitizer: sanitizer)
            let outcome = RunClassifier.outcome(build: build, test: test, parsed: parsed)
            return report(outcome, tests: parsed.tests, log: outcome == .passed ? "" : test.output)
        } catch is CancellationError {
            return report(.infrastructureError(String(localized: "Ejecución cancelada.", comment: "Error detail: the test run was cancelled")))
        } catch {
            return report(.infrastructureError(error.localizedDescription))
        }
    }
}
