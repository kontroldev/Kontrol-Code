import Foundation
import Testing
@testable import KontrolCode

/// Paquetes temporales de esta suite; se borran al terminar (trait `.removingDirectory`).
/// Vive fuera del tipo porque el atributo `@Suite` no puede referirse a la propia suite.
nonisolated let integrationWorkspaceRoot = FileManager.default.temporaryDirectory
    .appending(path: "KontrolCodeIntegration-\(UUID().uuidString)", directoryHint: .isDirectory)

/// Ejecuta el compilador real. Validan a la vez el ejecutor y el contenido:
/// cada solución de referencia debe pasar y cada plantilla debe compilar pero fallar.
@Suite("Ejecutor con el toolchain real", .tags(.integration), .timeLimit(.minutes(15)),
       .removingDirectory(integrationWorkspaceRoot))
struct ChallengeRunnerIntegrationTests {
    nonisolated static let catalog: ChallengeCatalog? = try? ChallengeCatalogLoader.load(from: .main)
    nonisolated static var workspaceRoot: URL { integrationWorkspaceRoot }

    /// Tiempo de tests holgado: las compilaciones en paralelo compiten por la CPU.
    let runner = ChallengeRunner(workspaceRoot: Self.workspaceRoot, testTimeout: .seconds(60))

    private func challenge(_ id: String) throws -> Challenge {
        try #require(Self.catalog?.challenge(id: id))
    }

    /// Los tests parametrizados de abajo se quedarían sin casos (y en verde) si el catálogo no
    /// cargara; este test hace visible ese fallo.
    @Test("El catálogo incluido se carga para los tests parametrizados")
    func catalogLoads() throws {
        let catalog = try #require(Self.catalog, "No se pudo cargar el catálogo de retos incluido en la app")
        #expect(catalog.count == 20)
    }

    @Test("La solución de referencia supera todos los tests", arguments: catalog?.challenges ?? [])
    func referenceSolutionPasses(challenge: Challenge) async {
        let report = await runner.run(challenge: challenge, code: challenge.referenceSolution)
        #expect(report.outcome == .passed, "\(challenge.id): \(report.headline)\n\(report.log)")
        #expect(report.totalCount > 0)
    }

    @Test("La plantilla inicial compila pero no supera los tests", arguments: catalog?.challenges ?? [])
    func starterFails(challenge: Challenge) async {
        let report = await runner.run(challenge: challenge, code: challenge.starterCode)
        #expect(report.outcome == .testsFailed, "\(challenge.id): \(report.headline)\n\(report.log)")
    }

    @Test("Informa de errores de compilación con línea y sin rutas absolutas")
    func compilationError() async throws {
        let challenge = try challenge("fundamentos-colecciones")
        let code = "func evenNumbers(_ values: [Int]) -> [Int] {\n    return values + \"x\"\n}"
        let report = await runner.run(challenge: challenge, code: code)
        #expect(report.outcome == .compilationFailed)
        let error = try #require(report.diagnostics.first { $0.source == .solution && $0.severity == .error })
        #expect(error.line == 2)
        #expect(!report.log.contains(Self.workspaceRoot.path(percentEncoded: false)))
    }

    @Test("Detecta que no se respeta la firma pedida")
    func signatureMismatch() async throws {
        let challenge = try challenge("fundamentos-colecciones")
        let report = await runner.run(challenge: challenge, code: "func pares(_ values: [Int]) -> [Int] { values }")
        #expect(report.outcome == .compilationFailed)
        #expect(report.diagnostics.contains { $0.source == .tests })
    }

    @Test("Detiene un bucle infinito por tiempo")
    func infiniteLoop() async throws {
        let challenge = try challenge("fundamentos-bucles")
        let shortRunner = ChallengeRunner(workspaceRoot: Self.workspaceRoot, testTimeout: .seconds(3))
        let code = "func sumOfMultiples(below limit: Int) -> Int {\n    while true {}\n}"
        let report = await shortRunner.run(challenge: challenge, code: code)
        #expect(report.outcome == .timedOut)
    }

    @Test("Detecta un fallo en tiempo de ejecución")
    func runtimeCrash() async throws {
        let challenge = try challenge("fundamentos-colecciones")
        let code = "func evenNumbers(_ values: [Int]) -> [Int] {\n    [values[99]]\n}"
        let report = await runner.run(challenge: challenge, code: code)
        #expect(report.outcome == .crashed)
    }
}
