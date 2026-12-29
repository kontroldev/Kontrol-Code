import Darwin
import Synchronization

/// Registro de los grupos de procesos que siguen en marcha.
///
/// Cada ejecución crea su propio grupo de procesos y solo el bucle de espera de
/// `POSIXProcessExecutor` lo termina. Si la app se cierra a mitad de una ejecución, ese bucle
/// desaparece con ella: este registro permite matar todos los grupos al terminar la app para
/// no dejar huérfanos (por ejemplo, un test con un bucle infinito consumiendo CPU).
nonisolated final class ProcessGroupRegistry: Sendable {
    static let shared = ProcessGroupRegistry()

    private let groups = Mutex<Set<pid_t>>([])

    func insert(_ processGroup: pid_t) {
        groups.withLock { _ = $0.insert(processGroup) }
    }

    func remove(_ processGroup: pid_t) {
        groups.withLock { _ = $0.remove(processGroup) }
    }

    var activeGroups: Set<pid_t> {
        groups.withLock { $0 }
    }

    /// Envía `SIGKILL` a todos los grupos registrados. Es síncrono para poder llamarlo
    /// desde `applicationWillTerminate`.
    func terminateAll() {
        let all = groups.withLock { groups in
            defer { groups.removeAll() }
            return groups
        }
        for processGroup in all {
            kill(-processGroup, SIGKILL)
        }
    }
}
