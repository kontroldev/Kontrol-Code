import Foundation

/// Serializa operaciones asíncronas que comparten una clave.
///
/// El ejecutor reutiliza un directorio por reto para aprovechar la compilación incremental;
/// dos ejecuciones simultáneas del mismo reto se pisarían los archivos. Con esta cola, las
/// ejecuciones del mismo reto esperan su turno y las de retos distintos siguen en paralelo.
actor KeyedSerialQueue {
    private var tails: [String: Task<Void, Never>] = [:]

    func run<T: Sendable>(key: String, operation: @escaping @Sendable () async -> T) async -> T {
        let previous = tails[key]
        let task = Task {
            await previous?.value
            return await operation()
        }
        let tail = Task { _ = await task.value }
        tails[key] = tail
        // La operación corre en una tarea no estructurada: hay que reenviarle la cancelación
        // de quien llama para que el ejecutor pueda detener el proceso.
        let result = await withTaskCancellationHandler {
            await task.value
        } onCancel: {
            task.cancel()
        }
        // Libera la entrada si nadie más se ha encolado detrás.
        if tails[key] == tail { tails[key] = nil }
        return result
    }
}
