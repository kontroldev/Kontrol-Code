import Foundation
import Testing
@testable import KontrolCode

@Suite("Cola serie por clave")
struct KeyedSerialQueueTests {
    actor Probe {
        private var running: [String: Int] = [:]
        private(set) var maxRunningPerKey: [String: Int] = [:]
        private var totalRunning = 0
        private(set) var maxTotalRunning = 0

        func enter(_ key: String) {
            running[key, default: 0] += 1
            totalRunning += 1
            maxRunningPerKey[key] = max(maxRunningPerKey[key] ?? 0, running[key, default: 0])
            maxTotalRunning = max(maxTotalRunning, totalRunning)
        }

        func leave(_ key: String) {
            running[key, default: 0] -= 1
            totalRunning -= 1
        }
    }

    @Test("Nunca solapa operaciones con la misma clave")
    func serializesPerKey() async {
        let queue = KeyedSerialQueue()
        let probe = Probe()
        await withTaskGroup(of: Void.self) { group in
            for index in 0..<8 {
                let key = index.isMultiple(of: 2) ? "a" : "b"
                group.addTask {
                    await queue.run(key: key) {
                        await probe.enter(key)
                        await Task.yield()
                        await probe.leave(key)
                    }
                }
            }
        }
        #expect(await probe.maxRunningPerKey["a"] == 1)
        #expect(await probe.maxRunningPerKey["b"] == 1)
    }

    /// Sin depender de tiempos: la operación de "a" solo termina cuando la de "b" se ejecuta.
    /// Si las claves distintas se serializaran, el test se bloquearía y fallaría por tiempo.
    @Test("Ejecuta en paralelo operaciones con claves distintas", .timeLimit(.minutes(1)))
    func differentKeysRunConcurrently() async {
        let queue = KeyedSerialQueue()
        let (gate, opener) = AsyncStream<Void>.makeStream()
        async let first: Void = queue.run(key: "a") {
            for await _ in gate {}
        }
        async let second: Void = queue.run(key: "b") {
            opener.finish()
        }
        _ = await (first, second)
    }

    @Test("Propaga la cancelación a la operación", .timeLimit(.minutes(1)))
    func propagatesCancellation() async {
        let queue = KeyedSerialQueue()
        let task = Task {
            await queue.run(key: "k") { () -> Bool in
                try? await Task.sleep(for: .seconds(60))
                return Task.isCancelled
            }
        }
        task.cancel()
        #expect(await task.value)
    }

    @Test("Devuelve el resultado de cada operación")
    func returnsResults() async {
        let queue = KeyedSerialQueue()
        let first = await queue.run(key: "k") { 1 }
        let second = await queue.run(key: "k") { 2 }
        #expect(first == 1)
        #expect(second == 2)
    }
}
