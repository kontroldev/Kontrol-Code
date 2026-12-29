import Foundation
import Testing
@testable import KontrolCode

@Suite("Ejecución de procesos")
struct POSIXProcessExecutorTests {
    let executor = POSIXProcessExecutor()
    let shell = URL(filePath: "/bin/sh")

    @Test("Captura la salida estándar y de error y el código de salida")
    func capturesOutput() async throws {
        let result = try await executor.run(
            executable: shell, arguments: ["-c", "echo hola; echo error >&2; exit 3"],
            workingDirectory: FileManager.default.temporaryDirectory, environment: [:], timeout: .seconds(10))
        #expect(result.exitCode == 3)
        #expect(result.output.contains("hola"))
        #expect(result.output.contains("error"))
        #expect(!result.timedOut)
    }

    @Test("Usa el directorio de trabajo indicado")
    func workingDirectory() async throws {
        let directory = try Fixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: directory) }
        let result = try await executor.run(
            executable: shell, arguments: ["-c", "pwd -P"],
            workingDirectory: directory, environment: [:], timeout: .seconds(10))
        #expect(result.output.trimmingCharacters(in: .whitespacesAndNewlines)
            .hasSuffix(directory.lastPathComponent))
    }

    @Test("Solo pasa las variables de entorno indicadas")
    func environment() async throws {
        let result = try await executor.run(
            executable: URL(filePath: "/usr/bin/env"), arguments: [],
            workingDirectory: FileManager.default.temporaryDirectory,
            environment: ["SOLO_ESTA": "1"], timeout: .seconds(10))
        #expect(result.output.trimmingCharacters(in: .whitespacesAndNewlines) == "SOLO_ESTA=1")
    }

    @Test("Detiene el proceso y sus hijos al agotar el tiempo", .timeLimit(.minutes(1)))
    func timeoutKillsProcessTree() async throws {
        let marker = FileManager.default.temporaryDirectory.appending(path: "kontrol-child-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: marker) }
        let start = ContinuousClock.now
        // El hijo escribiría el marcador tras 3 s si sobreviviera al timeout.
        let result = try await executor.run(
            executable: shell,
            arguments: ["-c", "(sleep 3; touch '\(marker.path(percentEncoded: false))') & sleep 30"],
            workingDirectory: FileManager.default.temporaryDirectory, environment: [:],
            timeout: .milliseconds(500))
        #expect(result.timedOut)
        #expect(ContinuousClock.now - start < .seconds(5))
        try await Task.sleep(for: .seconds(4))
        #expect(!FileManager.default.fileExists(atPath: marker.path(percentEncoded: false)))
    }

    @Test("Detiene un proceso que escribe demasiada salida", .timeLimit(.minutes(1)))
    func stopsOutputFlood() async throws {
        let limited = POSIXProcessExecutor(maxOutputBytes: 1_024, maxOutputFileBytes: 256 * 1_024)
        let result = try await limited.run(
            executable: URL(filePath: "/usr/bin/yes"), arguments: [],
            workingDirectory: FileManager.default.temporaryDirectory, environment: [:],
            timeout: .seconds(30))
        #expect(result.outputLimitExceeded)
        #expect(!result.timedOut)
        #expect(result.output.utf8.count <= 1_024)
    }

    @Test("La cancelación detiene el proceso y lanza CancellationError", .timeLimit(.minutes(1)))
    func cancellationStopsProcess() async {
        let start = ContinuousClock.now
        let task = Task {
            try await executor.run(
                executable: shell, arguments: ["-c", "sleep 30"],
                workingDirectory: FileManager.default.temporaryDirectory, environment: [:],
                timeout: .seconds(60))
        }
        try? await Task.sleep(for: .milliseconds(200))
        task.cancel()
        await #expect(throws: CancellationError.self) { try await task.value }
        #expect(ContinuousClock.now - start < .seconds(10))
    }

    @Test("No deja grupos de procesos registrados al terminar")
    func unregistersProcessGroup() async throws {
        let registry = ProcessGroupRegistry()
        let tracked = POSIXProcessExecutor(registry: registry)
        _ = try await tracked.run(
            executable: shell, arguments: ["-c", "exit 0"],
            workingDirectory: FileManager.default.temporaryDirectory, environment: [:], timeout: .seconds(10))
        #expect(registry.activeGroups.isEmpty)
    }

    @Test("Al cerrar la app se matan los procesos en marcha", .timeLimit(.minutes(1)))
    func terminateAllKillsRunningGroups() async throws {
        let registry = ProcessGroupRegistry()
        let tracked = POSIXProcessExecutor(registry: registry)
        let task = Task {
            try await tracked.run(
                executable: shell, arguments: ["-c", "sleep 30"],
                workingDirectory: FileManager.default.temporaryDirectory, environment: [:],
                timeout: .seconds(60))
        }
        while registry.activeGroups.isEmpty {
            try await Task.sleep(for: .milliseconds(20))
        }
        registry.terminateAll()
        let result = try await task.value
        #expect(result.exitCode == 128 + SIGKILL)
        #expect(!result.timedOut)
    }

    @Test("Falla con un ejecutable inexistente")
    func missingExecutable() async {
        await #expect(throws: ProcessExecutionError.self) {
            try await executor.run(
                executable: URL(filePath: "/no/existe"), arguments: [],
                workingDirectory: FileManager.default.temporaryDirectory, environment: [:], timeout: .seconds(1))
        }
    }

    @Test("Traduce el estado de waitpid", arguments: [(Int32(0x0300), Int32(3)), (Int32(0x0009), Int32(137)), (Int32(0), Int32(0))])
    func exitCodeTranslation(status: Int32, expected: Int32) {
        #expect(POSIXProcessExecutor.exitCode(from: status) == expected)
    }
}

@Suite("Paquete temporal del reto")
struct ChallengeWorkspaceTests {
    @Test("Escribe el manifiesto, el código y los tests")
    func writesFiles() throws {
        let root = try Fixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: root) }
        let workspace = ChallengeWorkspace(root: root, challengeID: "reto")
        try workspace.prepare(code: "let a = 1", tests: "import Testing")

        #expect(try String(contentsOf: workspace.solutionFile, encoding: .utf8) == "let a = 1\n")
        #expect(try String(contentsOf: workspace.testsFile, encoding: .utf8) == "import Testing\n")
        #expect(try String(contentsOf: workspace.manifestFile, encoding: .utf8) == ChallengeWorkspace.manifest)
    }

    @Test("No reescribe archivos sin cambios (compilación incremental)")
    func keepsUnchangedFiles() throws {
        let root = try Fixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: root) }
        let workspace = ChallengeWorkspace(root: root, challengeID: "reto")
        try workspace.prepare(code: "let a = 1", tests: "t")
        let path = workspace.manifestFile.path(percentEncoded: false)
        let oldDate = Date(timeIntervalSince1970: 1_000)
        try FileManager.default.setAttributes([.modificationDate: oldDate], ofItemAtPath: path)

        try workspace.prepare(code: "let a = 2", tests: "t")
        let date = try FileManager.default.attributesOfItem(atPath: path)[.modificationDate] as? Date
        #expect(date == oldDate)
        #expect(try String(contentsOf: workspace.solutionFile, encoding: .utf8) == "let a = 2\n")
    }

    @Test("Elimina el archivo de eventos de la ejecución anterior")
    func removesOldEvents() throws {
        let root = try Fixtures.temporaryDirectory()
        defer { try? FileManager.default.removeItem(at: root) }
        let workspace = ChallengeWorkspace(root: root, challengeID: "reto")
        try workspace.prepare(code: "a", tests: "t")
        try "viejo".write(to: workspace.eventsFile, atomically: true, encoding: .utf8)
        try workspace.prepare(code: "a", tests: "t")
        #expect(!FileManager.default.fileExists(atPath: workspace.eventsFile.path(percentEncoded: false)))
    }
}
