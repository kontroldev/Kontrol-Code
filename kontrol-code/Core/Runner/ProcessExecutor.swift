import Foundation
import Darwin

nonisolated struct ProcessResult: Sendable, Equatable {
    var exitCode: Int32
    var output: String
    var timedOut: Bool
    /// `true` si el proceso se detuvo por escribir más salida de la permitida.
    var outputLimitExceeded = false
}

nonisolated enum ProcessExecutionError: Error, Equatable, Sendable {
    case spawnFailed(errno: Int32)
    case waitFailed(errno: Int32)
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
///   (SwiftPM lanza subprocesos) si se supera el tiempo o se cancela la tarea. El grupo se
///   registra en `ProcessGroupRegistry` para matarlo también si la app se cierra.
/// - Solo hereda los descriptores estándar (`POSIX_SPAWN_CLOEXEC_DEFAULT`).
/// - La salida estándar y de error se escriben en un archivo para evitar bloqueos de tubería.
///   El tamaño de ese archivo se vigila: si supera `maxOutputFileBytes` (p. ej. un `print`
///   dentro de un bucle infinito), se detiene el proceso para no llenar el disco.
nonisolated struct POSIXProcessExecutor: ProcessExecuting {
    /// Tamaño máximo de salida que se conserva (los errores relevantes están al principio).
    var maxOutputBytes = 256 * 1024
    /// Tamaño máximo que puede alcanzar el archivo de salida antes de detener el proceso.
    var maxOutputFileBytes: Int64 = 16 * 1024 * 1024
    var pollInterval: Duration = .milliseconds(40)
    var registry: ProcessGroupRegistry = .shared

    @concurrent
    func run(
        executable: URL,
        arguments: [String],
        workingDirectory: URL,
        environment: [String: String],
        timeout: Duration
    ) async throws -> ProcessResult {
        try Task.checkCancellation()

        let outputURL = FileManager.default.temporaryDirectory
            .appending(path: "kontrol-\(UUID().uuidString).log")
        let outputPath = outputURL.path(percentEncoded: false)
        defer { try? FileManager.default.removeItem(at: outputURL) }

        let pid = try spawn(
            executable: executable,
            arguments: arguments,
            workingDirectory: workingDirectory,
            environment: environment,
            outputPath: outputPath
        )
        registry.insert(pid)
        defer { registry.remove(pid) }

        let clock = ContinuousClock()
        let deadline = clock.now.advanced(by: timeout)
        var timedOut = false
        var outputLimitExceeded = false
        var waitError: Int32?

        // Se espera a que el proceso principal termine *sin recogerlo* (`WNOWAIT`): mientras
        // siga como zombi, su PID (y por tanto el identificador del grupo) no se puede
        // reutilizar, así que el `kill(-pid, …)` posterior nunca alcanza a un proceso ajeno.
        while true {
            var info = siginfo_t()
            let result = waitid(P_PID, id_t(pid), &info, WEXITED | WNOHANG | WNOWAIT)
            if result == 0 && info.si_pid == pid { break }
            if result == -1 && errno != EINTR {
                waitError = errno
                break
            }
            if Task.isCancelled { break }
            if clock.now >= deadline {
                timedOut = true
                break
            }
            if Self.fileSize(atPath: outputPath) > maxOutputFileBytes {
                outputLimitExceeded = true
                break
            }
            try? await Task.sleep(for: pollInterval)
        }

        // Termina el árbol completo (incluidos huérfanos que sigan en el grupo) y recoge al hijo.
        kill(-pid, SIGKILL)
        var status: Int32 = 0
        while waitpid(pid, &status, 0) == -1 && errno == EINTR {}

        if Task.isCancelled { throw CancellationError() }
        if let waitError { throw ProcessExecutionError.waitFailed(errno: waitError) }

        let data = Self.readPrefix(of: outputURL, maxBytes: maxOutputBytes)
        return ProcessResult(
            exitCode: Self.exitCode(from: status),
            output: String(decoding: data, as: UTF8.self),
            timedOut: timedOut,
            outputLimitExceeded: outputLimitExceeded
        )
    }

    /// Lee como mucho `maxBytes` del principio de un archivo, sin cargarlo entero en memoria.
    static func readPrefix(of url: URL, maxBytes: Int) -> Data {
        guard let handle = try? FileHandle(forReadingFrom: url) else { return Data() }
        defer { try? handle.close() }
        return (try? handle.read(upToCount: maxBytes)) ?? Data()
    }

    static func fileSize(atPath path: String) -> Int64 {
        var info = stat()
        return stat(path, &info) == 0 ? Int64(info.st_size) : 0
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
        posix_spawn_file_actions_addchdir(&fileActions, workingDirectory.path(percentEncoded: false))

        var attributes = posix_spawnattr_t(nil as OpaquePointer?)
        posix_spawnattr_init(&attributes)
        defer { posix_spawnattr_destroy(&attributes) }
        posix_spawnattr_setpgroup(&attributes, 0)
        posix_spawnattr_setflags(&attributes, Int16(POSIX_SPAWN_SETPGROUP | POSIX_SPAWN_CLOEXEC_DEFAULT))

        let argv = [executable.path(percentEncoded: false)] + arguments
        let envp = environment.map { "\($0.key)=\($0.value)" }

        // Arrays de C terminados en NULL; se liberan al salir.
        let argvPointers: [UnsafeMutablePointer<CChar>?] = argv.map { strdup($0) } + [nil]
        let envPointers: [UnsafeMutablePointer<CChar>?] = envp.map { strdup($0) } + [nil]
        defer {
            argvPointers.forEach { free($0) }
            envPointers.forEach { free($0) }
        }

        var pid: pid_t = 0
        let result = posix_spawn(&pid, argv[0], &fileActions, &attributes, argvPointers, envPointers)
        guard result == 0 else { throw ProcessExecutionError.spawnFailed(errno: result) }
        return pid
    }
}
