import Foundation
import Testing
@testable import KontrolCode

@Suite("Lectura del flujo de eventos de Swift Testing")
struct TestEventStreamParserTests {
    let sanitizer = OutputSanitizer(workspace: URL(filePath: "/tmp/ws"), homeDirectory: URL(filePath: "/Users/alumna"))

    private func testRecord(_ id: String, name: String, line: Int) -> String {
        #"{"kind":"test","payload":{"displayName":"\#(name)","id":"\#(id)","kind":"function","name":"f()","sourceLocation":{"line":\#(line),"column":2,"fileID":"x"}},"version":0}"#
    }

    private func event(_ kind: String, id: String? = nil, text: String = "", extra: String = "") -> String {
        let testID = id.map { #","testID":"\#($0)""# } ?? ""
        return #"{"kind":"event","payload":{"kind":"\#(kind)","messages":[{"symbol":"fail","text":"\#(text)"}]\#(testID)\#(extra)},"version":0}"#
    }

    @Test("Distingue tests superados y fallidos y los ordena por línea")
    func passAndFail() {
        let stream = [
            testRecord("b", name: "Segundo", line: 9),
            testRecord("a", name: "Primero", line: 3),
            event("runStarted"),
            event("testStarted", id: "a"), event("testStarted", id: "b"),
            event("issueRecorded", id: "b", text: "Expectation failed: 1 == 2", extra: #","issue":{"isKnown":false}"#),
            event("testEnded", id: "a"), event("testEnded", id: "b"),
            event("runEnded"),
        ].joined(separator: "\n")

        let parsed = TestEventStreamParser.parse(stream, sanitizer: sanitizer)
        #expect(parsed.runCompleted)
        #expect(parsed.tests.map(\.name) == ["Primero", "Segundo"])
        #expect(parsed.tests.map(\.status) == [.passed, .failed])
        #expect(parsed.tests[1].messages == ["Expectation failed: 1 == 2"])
    }

    @Test("Marca como no terminado un test que empezó y no acabó (fallo en ejecución)")
    func crashedRun() {
        let stream = [
            testRecord("a", name: "A", line: 1),
            event("testStarted", id: "a"),
        ].joined(separator: "\n")
        let parsed = TestEventStreamParser.parse(stream, sanitizer: sanitizer)
        #expect(!parsed.runCompleted)
        #expect(parsed.tests.first?.status == .notFinished)
    }

    @Test("Ignora problemas conocidos (withKnownIssue) y tests omitidos")
    func knownIssuesAndSkips() {
        let stream = [
            testRecord("a", name: "A", line: 1),
            testRecord("b", name: "B", line: 2),
            event("issueRecorded", id: "a", text: "conocido", extra: #","issue":{"isKnown":true}"#),
            event("testEnded", id: "a"),
            event("testSkipped", id: "b"),
            event("runEnded"),
        ].joined(separator: "\n")
        let parsed = TestEventStreamParser.parse(stream, sanitizer: sanitizer)
        #expect(parsed.tests.map(\.status) == [.passed, .skipped])
    }

    @Test("Ignora líneas corruptas o de tipos desconocidos")
    func ignoresGarbage() {
        let stream = ["no json", #"{"kind":"futuro","payload":{}}"#, testRecord("a", name: "A", line: 1),
                      event("testEnded", id: "a"), event("runEnded")].joined(separator: "\n")
        let parsed = TestEventStreamParser.parse(stream, sanitizer: sanitizer)
        #expect(parsed.tests.count == 1)
        #expect(parsed.tests.first?.status == .passed)
    }

    @Test("Elimina rutas absolutas de los mensajes")
    func sanitizesMessages() {
        let stream = [
            testRecord("a", name: "A", line: 1),
            event("issueRecorded", id: "a", text: "fallo en /tmp/ws/Tests/x.swift de /Users/alumna/doc"),
            event("testEnded", id: "a"), event("runEnded"),
        ].joined(separator: "\n")
        let message = TestEventStreamParser.parse(stream, sanitizer: sanitizer).tests.first?.messages.first ?? ""
        #expect(!message.contains("/tmp/ws"))
        #expect(!message.contains("/Users/alumna"))
    }

    @Test("Un flujo vacío no tiene tests ni fin de ejecución")
    func emptyStream() {
        let parsed = TestEventStreamParser.parse("", sanitizer: sanitizer)
        #expect(parsed.tests.isEmpty)
        #expect(!parsed.runCompleted)
    }
}

@Suite("Diagnósticos del compilador")
struct DiagnosticsParserTests {
    @Test("Extrae errores con línea, columna y origen, sin códigos de color")
    func parsesErrors() {
        let output = """
        Building for debugging...
        /private/tmp/ws/Sources/Solution/Solution.swift:3:12: \u{1B}[1;31merror: \u{1B}[1;39mcannot find 'x' in scope\u{1B}[0m
        /tmp/ws/Tests/SolutionTests/SolutionTests.swift:5:9: error: cannot find 'evenNumbers' in scope
        /tmp/ws/Sources/Solution/Solution.swift:1:5: warning: variable 'y' was never used
        error: Build failed
        """
        let diagnostics = DiagnosticsParser.parse(output)
        #expect(diagnostics.count == 3)
        #expect(diagnostics[0] == CompilerDiagnostic(source: .solution, line: 3, column: 12, severity: .error,
                                                     message: "cannot find 'x' in scope"))
        #expect(diagnostics[1].source == .tests)
        #expect(diagnostics[2].severity == .warning)
    }

    @Test("Elimina diagnósticos duplicados")
    func deduplicates() {
        let line = "/w/Sources/Solution/Solution.swift:1:1: error: boom"
        #expect(DiagnosticsParser.parse("\(line)\n\(line)").count == 1)
    }

    @Test("No devuelve nada si no hay diagnósticos")
    func noDiagnostics() {
        #expect(DiagnosticsParser.parse("error: Build failed\nld: algo").isEmpty)
    }
}

@Suite("Saneado de la salida")
struct OutputSanitizerTests {
    @Test("Sustituye el directorio del reto, también con el prefijo /private")
    func replacesWorkspace() {
        let sanitizer = OutputSanitizer(workspace: URL(filePath: "/tmp/ws/reto"), homeDirectory: nil)
        #expect(sanitizer.sanitize("/private/tmp/ws/reto/Sources/a.swift") == "<reto>/Sources/a.swift")
        #expect(sanitizer.sanitize("/tmp/ws/reto/b.swift") == "<reto>/b.swift")
    }

    @Test("Anonimiza cualquier carpeta de usuario")
    func anonymizesUsers() {
        let sanitizer = OutputSanitizer(workspace: nil, homeDirectory: URL(filePath: "/Users/ana"))
        #expect(sanitizer.sanitize("/Users/ana/x y /Users/otra/z") == "~/x y ~/z")
    }

    @Test("Elimina códigos ANSI")
    func stripsANSI() {
        #expect(OutputSanitizer.stripANSI("\u{1B}[1;31merror\u{1B}[0m") == "error")
    }
}

@Suite("Clasificación del resultado")
struct RunClassifierTests {
    let ok = ProcessResult(exitCode: 0, output: "", timedOut: false)
    let failed = ProcessResult(exitCode: 1, output: "", timedOut: false)
    let timeout = ProcessResult(exitCode: 137, output: "", timedOut: true)

    private func parsed(_ statuses: [TestCaseResult.Status], completed: Bool = true) -> ParsedTestRun {
        ParsedTestRun(
            tests: statuses.enumerated().map { TestCaseResult(id: "\($0)", name: "t\($0)", status: $1, messages: []) },
            runCompleted: completed
        )
    }

    @Test("Todos los tests superados")
    func passed() {
        #expect(RunClassifier.outcome(build: ok, test: failed, parsed: parsed([.passed, .passed])) == .passed)
    }

    @Test("Algún test falla")
    func testsFailed() {
        #expect(RunClassifier.outcome(build: ok, test: failed, parsed: parsed([.passed, .failed])) == .testsFailed)
    }

    @Test("Error de compilación")
    func compilation() {
        #expect(RunClassifier.outcome(build: failed, test: nil, parsed: nil) == .compilationFailed)
    }

    @Test("Tiempo agotado al compilar o al ejecutar")
    func timeouts() {
        #expect(RunClassifier.outcome(build: timeout, test: nil, parsed: nil) == .timedOut)
        #expect(RunClassifier.outcome(build: ok, test: timeout, parsed: parsed([.notFinished], completed: false)) == .timedOut)
    }

    @Test("La ejecución se interrumpe sin evento final")
    func crashed() {
        #expect(RunClassifier.outcome(build: ok, test: failed, parsed: parsed([.passed, .notFinished], completed: false)) == .crashed)
    }

    @Test("Un reto sin tests es un error de infraestructura")
    func noTests() {
        guard case .infrastructureError = RunClassifier.outcome(build: ok, test: ok, parsed: parsed([])) else {
            Issue.record("Se esperaba infrastructureError")
            return
        }
    }

    @Test("Demasiada salida al compilar o al ejecutar")
    func outputLimit() {
        let flooded = ProcessResult(exitCode: 137, output: "", timedOut: false, outputLimitExceeded: true)
        #expect(RunClassifier.outcome(build: flooded, test: nil, parsed: nil) == .outputLimitExceeded)
        #expect(RunClassifier.outcome(build: ok, test: flooded, parsed: parsed([.notFinished], completed: false)) == .outputLimitExceeded)
    }

    @Test("Tests omitidos no cuentan como superados")
    func skippedIsNotPassed() {
        #expect(RunClassifier.outcome(build: ok, test: ok, parsed: parsed([.passed, .skipped])) == .testsFailed)
    }
}

@Suite("Versión de Swift")
struct SwiftVersionTests {
    @Test("Lee versiones de Xcode y de swift.org", arguments: [
        ("swift-driver version: 1.168.6 Apple Swift version 6.4.4 (swiftlang-6.4.4.3.6)", "6.4.4"),
        ("Swift version 6.0.3 (swift-6.0.3-RELEASE)", "6.0.3"),
        ("Apple Swift version 6.1 (swiftlang-6.1.0.110.21)", "6.1.0"),
    ])
    func parses(output: String, expected: String) {
        #expect(SwiftVersion.parse(versionOutput: output)?.description == expected)
    }

    @Test("Devuelve nil si no reconoce la salida")
    func unreadable() {
        #expect(SwiftVersion.parse(versionOutput: "command not found") == nil)
    }

    @Test("Compara versiones")
    func comparison() {
        #expect(SwiftVersion(major: 5, minor: 10, patch: 1) < .minimumSupported)
        #expect(SwiftVersion(major: 6, minor: 0, patch: 0) >= .minimumSupported)
        #expect(SwiftVersion(major: 6, minor: 1, patch: 0) > SwiftVersion(major: 6, minor: 0, patch: 9))
    }
}
