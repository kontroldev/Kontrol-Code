import Foundation
import Testing
@testable import KontrolCode

extension Tag {
    /// Tests que lanzan el toolchain real de Swift (más lentos).
    @Tag static var integration: Self
}

/// Datos de prueba compartidos.
enum Fixtures {
    static func metadataJSON(
        id: String = "fundamentos-ejemplo",
        number: Int = 1,
        hints: [String] = ["Pista conceptual", "Pista de estrategia"],
        originKind: String = "original",
        sourceURL: String? = nil,
        route: String = "fundamentos"
    ) -> String {
        let source = sourceURL.map { #", "sourceURL": "\#($0)""# } ?? ""
        let hintsJSON = hints.map { "\"\($0)\"" }.joined(separator: ", ")
        return """
        {
          "id": "\(id)", "version": 1, "number": \(number), "title": "Ejemplo",
          "summary": "Resumen", "route": "\(route)", "difficulty": "principiante",
          "origin": { "kind": "\(originKind)", "author": "Autor", "license": "MIT"\(source) },
          "objectives": ["Objetivo"], "signature": "func f() -> Int", "estimatedMinutes": 5,
          "hints": [\(hintsJSON)], "rubric": ["Criterio"]
        }
        """
    }

    static let validTests = """
    import Testing
    @testable import Solution

    @Test func example() { #expect(f() == 1) }
    """

    static func challengeText(
        meta: String = metadataJSON(),
        statement: String = "Enunciado",
        starter: String = "func f() -> Int { 0 }",
        tests: String = validTests,
        solution: String = "func f() -> Int { 1 }"
    ) -> String {
        """
        ::: meta
        \(meta)
        ::: statement
        \(statement)
        ::: starter
        \(starter)
        ::: tests
        \(tests)
        ::: solution
        \(solution)
        """
    }

    static func challenge(id: String = "fundamentos-ejemplo", number: Int = 1,
                          route: String = "fundamentos") throws -> Challenge {
        try ChallengeFileParser.parse(challengeText(meta: metadataJSON(id: id, number: number, route: route)))
    }

    static func report(_ outcome: RunOutcome, tests: [TestCaseResult] = [],
                       diagnostics: [CompilerDiagnostic] = []) -> RunReport {
        RunReport(outcome: outcome, tests: tests, diagnostics: diagnostics, log: "", duration: .zero)
    }

    static func temporaryDirectory() throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appending(path: "KontrolCodeTests-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }
}

/// Ejecutor falso que devuelve respuestas predefinidas según el ejecutable y los argumentos.
nonisolated final class FakeProcessExecutor: ProcessExecuting, @unchecked Sendable {
    typealias Handler = @Sendable (URL, [String]) -> ProcessResult

    private let lock = NSLock()
    private var _calls: [(URL, [String])] = []
    private let handler: Handler

    init(handler: @escaping Handler) {
        self.handler = handler
    }

    var calls: [(URL, [String])] {
        lock.withLock { _calls }
    }

    func run(executable: URL, arguments: [String], workingDirectory: URL,
             environment: [String: String], timeout: Duration) async throws -> ProcessResult {
        lock.withLock { _calls.append((executable, arguments)) }
        return handler(executable, arguments)
    }
}
