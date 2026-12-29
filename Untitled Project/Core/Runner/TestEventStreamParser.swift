import Foundation

/// Resultado de interpretar el flujo de eventos JSON de Swift Testing.
nonisolated struct ParsedTestRun: Sendable, Equatable {
    var tests: [TestCaseResult]
    /// `true` si apareció el evento `runEnded`; si falta, el proceso terminó de forma abrupta.
    var runCompleted: Bool
}

/// Interpreta la salida de `swift test --event-stream-output-path … --event-stream-version 0`
/// (una línea JSON por registro). Es más fiable que analizar el texto de la consola.
nonisolated enum TestEventStreamParser {
    private struct Record: Decodable {
        var kind: String
        var payload: Payload
    }

    private struct Payload: Decodable {
        var kind: String?
        var id: String?
        var displayName: String?
        var name: String?
        var testID: String?
        var messages: [Message]?
        var issue: Issue?
        var sourceLocation: SourceLocation?
    }

    private struct Message: Decodable {
        var symbol: String
        var text: String
    }

    private struct Issue: Decodable {
        var isKnown: Bool?
    }

    private struct SourceLocation: Decodable {
        var line: Int
    }

    private struct TestInfo {
        var name: String
        var line: Int
        var started = false
        var ended = false
        var skipped = false
        var issues: [String] = []
    }

    static func parse(_ jsonLines: String, sanitizer: OutputSanitizer) -> ParsedTestRun {
        let decoder = JSONDecoder()
        var tests: [String: TestInfo] = [:]
        var runCompleted = false

        for line in jsonLines.split(separator: "\n") where !line.isEmpty {
            // Las líneas que no se puedan decodificar se ignoran: el formato puede añadir
            // campos o tipos de registro nuevos en futuras versiones del toolchain.
            guard let record = try? decoder.decode(Record.self, from: Data(line.utf8)) else { continue }
            let payload = record.payload

            switch (record.kind, payload.kind) {
            case ("test", "function"):
                guard let id = payload.id else { continue }
                let name = payload.displayName ?? payload.name ?? id
                tests[id, default: TestInfo(name: name, line: payload.sourceLocation?.line ?? .max)].name = name
            case ("event", "testStarted"):
                if let id = payload.testID { tests[id]?.started = true }
            case ("event", "testEnded"):
                if let id = payload.testID { tests[id]?.ended = true }
            case ("event", "testSkipped"):
                if let id = payload.testID { tests[id]?.skipped = true }
            case ("event", "issueRecorded"):
                guard let id = payload.testID, payload.issue?.isKnown != true else { continue }
                let text = (payload.messages ?? [])
                    .map { sanitizer.sanitize($0.text) }
                    .joined(separator: "\n")
                tests[id]?.issues.append(text.isEmpty ? String(localized: "Fallo sin descripción", comment: "Shown when a failing test reports no message") : text)
            case ("event", "runEnded"):
                runCompleted = true
            default:
                continue
            }
        }

        let results = tests
            .sorted { ($0.value.line, $0.key) < ($1.value.line, $1.key) }
            .map { id, info in
                TestCaseResult(id: id, name: info.name, status: status(for: info), messages: info.issues)
            }
        return ParsedTestRun(tests: results, runCompleted: runCompleted)
    }

    private static func status(for info: TestInfo) -> TestCaseResult.Status {
        if info.skipped { return .skipped }
        if !info.issues.isEmpty { return .failed }
        if info.ended { return .passed }
        return .notFinished
    }
}
