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

    @Test("Nunca solapa operaciones con la misma clave y sí con claves distintas")
    func serializesPerKey() async {
        let queue = KeyedSerialQueue()
        let probe = Probe()
        await withTaskGroup(of: Void.self) { group in
            for index in 0..<8 {
                let key = index.isMultiple(of: 2) ? "a" : "b"
                group.addTask {
                    await queue.run(key: key) {
                        await probe.enter(key)
                        try? await Task.sleep(for: .milliseconds(50))
                        await probe.leave(key)
                    }
                }
            }
        }
        #expect(await probe.maxRunningPerKey["a"] == 1)
        #expect(await probe.maxRunningPerKey["b"] == 1)
        #expect(await probe.maxTotalRunning == 2)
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
