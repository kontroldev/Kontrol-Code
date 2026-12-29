import Foundation
import Darwin

nonisolated struct ProcessResult: Sendable, Equatable {
    var exitCode: Int32
    var output: String
    var timedOut: Bool
}

nonisolated enum ProcessExecutionError: Error, Equatable, Sendable {
    case spawnFailed(errno: Int32)
    case outputUnavailable
}

/// Abstracción de la ejecución de procesos para poder sustituirla en tests.
nonisolated protocol ProcessExecuting: Sendable {
    func run(
        executable: URL,
        arguments: [String],
        workingDirectory: URL,
        environment: [String: String],
        timeout: Duration
    ) async throws -> ProcessResult
}

/// Ejecuta procesos con `posix_spawn`:
/// - El hijo se coloca en su propio grupo de procesos para poder terminar todo el árbol
///   (SwiftPM lanza subprocesos) si se supera el tiempo o se cancela la tarea.
/// - Solo hereda los descriptores estándar (`POSIX_SPAWN_CLOEXEC_DEFAULT`).
/// - La salida estándar y de error se escriben en un archivo para evitar bloqueos de tubería.
nonisolated struct POSIXProcessExecutor: ProcessExecuting {
    /// Tamaño máximo de salida que se conserva (los errores relevantes están al principio).
    var maxOutputBytes = 256 * 1024
    var pollInterval: Duration = .milliseconds(40)

    @concurrent
    func run(
        executable: URL,
        arguments: [String],
        workingDirectory: URL,
        environment: [String: String],
        timeout: Duration
    ) async throws -> ProcessResult {
        let outputURL = FileManager.default.temporaryDirectory
            .appending(path: "kontrol-\(UUID().uuidString).log")
        defer { try? FileManager.default.removeItem(at: outputURL) }

        let pid = try spawn(
            executable: executable,
            arguments: arguments,
            workingDirectory: workingDirectory,
            environment: environment,
            outputPath: outputURL.path(percentEncoded: false)
        )

        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: timeout)
        var status: Int32 = 0
        var timedOut = false

        while true {
            let result = waitpid(pid, &status, WNOHANG)
            if result == pid { break }
            if result == -1 && errno != EINTR { break }
            if clock.now >= deadline || Task.isCancelled {
                timedOut = !Task.isCancelled
                kill(-pid, SIGKILL)
                _ = waitpid(pid, &status, 0)
                break
            }
            try? await Task.sleep(for: pollInterval)
        }
        // Termina cualquier proceso huérfano que siga en el grupo.
        kill(-pid, SIGKILL)

        if Task.isCancelled { throw CancellationError() }

        let data = (try? Data(contentsOf: outputURL)) ?? Data()
        let output = String(decoding: data.prefix(maxOutputBytes), as: UTF8.self)
        return ProcessResult(exitCode: Self.exitCode(from: status), output: output, timedOut: timedOut)
    }

    /// Traduce el estado de `waitpid`: código de salida o 128 + número de señal.
    static func exitCode(from status: Int32) -> Int32 {
        let signal = status & 0x7f
        if signal == 0 { return (status >> 8) & 0xff }
        return 128 + signal
    }

    private func spawn(
        executable: URL,
        arguments: [String],
        workingDirectory: URL,
        environment: [String: String],
        outputPath: String
    ) throws -> pid_t {
        var fileActions = posix_spawn_file_actions_t(nil as OpaquePointer?)
        posix_spawn_file_actions_init(&fileActions)
        defer { posix_spawn_file_actions_destroy(&fileActions) }
        posix_spawn_file_actions_addopen(&fileActions, STDIN_FILENO, "/dev/null", O_RDONLY, 0)
        posix_spawn_file_actions_addopen(&fileActions, STDOUT_FILENO, outputPath, O_WRONLY | O_CREAT | O_TRUNC, 0o600)
        posix_spawn_file_actions_adddup2(&fileActions, STDOUT_FILENO, STDERR_FILENO)
        posix_spawn_file_actions_addchdir_np(&fileActions, workingDirectory.path(percentEncoded: false))

        var attributes = posix_spawnattr_t(nil as OpaquePointer?)
        posix_spawnattr_init(&attributes)
        defer { posix_spawnattr_destroy(&attributes) }
        posix_spawnattr_setpgroup(&attributes, 0)
        posix_spawnattr_setflags(&attributes, Int16(POSIX_SPAWN_SETPGROUP | POSIX_SPAWN_CLOEXEC_DEFAULT))

        let argv = [executable.path(percentEncoded: false)] + arguments
        let envp = environment.map { "\($0.key)=\($0.value)" }

        var pid: pid_t = 0
        let result = withCStringArray(argv) { argvPointer in
            withCStringArray(envp) { envPointer in
                posix_spawn(&pid, argv[0], &fileActions, &attributes, argvPointer, envPointer)
            }
        }
        guard result == 0 else { throw ProcessExecutionError.spawnFailed(errno: result) }
        return pid
    }

    private func withCStringArray<R>(
        _ strings: [String],
        _ body: (UnsafePointer<UnsafeMutablePointer<CChar>?>) -> R
    ) -> R {
        let pointers: [UnsafeMutablePointer<CChar>?] = strings.map { strdup($0) } + [nil]
        defer { pointers.forEach { free($0) } }
        return pointers.withUnsafeBufferPointer { buffer in
            body(buffer.baseAddress!)
        }
    }
}
