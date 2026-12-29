import Foundation

/// Paquete Swift temporal donde se compila y prueba el intento del alumno.
///
/// Estructura:
/// ```
/// <raíz>/<id-del-reto>/
///   Package.swift
///   Sources/Solution/Solution.swift        ← código del alumno
///   Tests/SolutionTests/SolutionTests.swift ← tests del reto
/// ```
/// Se reutiliza el mismo directorio por reto para aprovechar la compilación incremental.
nonisolated struct ChallengeWorkspace: Sendable {
    static let manifest = """
    // swift-tools-version: 6.0
    // Generado por Kontrol Code. No editar.
    import PackageDescription

    let package = Package(
        name: "KontrolChallenge",
        platforms: [.macOS(.v15)],
        targets: [
            .target(name: "Solution"),
            .testTarget(name: "SolutionTests", dependencies: ["Solution"])
        ]
    )

    """

    let directory: URL

    var solutionFile: URL { directory.appending(path: "Sources/Solution/Solution.swift") }
    var testsFile: URL { directory.appending(path: "Tests/SolutionTests/SolutionTests.swift") }
    var manifestFile: URL { directory.appending(path: "Package.swift") }
    var eventsFile: URL { directory.appending(path: "events.jsonl") }

    init(root: URL, challengeID: String) {
        directory = root.appending(path: challengeID, directoryHint: .isDirectory)
    }

    /// Escribe los archivos del paquete. Solo reescribe los que cambian para no invalidar
    /// la compilación incremental de SwiftPM.
    func prepare(code: String, tests: String) throws {
        try writeIfChanged(Self.manifest, to: manifestFile)
        try writeIfChanged(code.hasSuffix("\n") ? code : code + "\n", to: solutionFile)
        try writeIfChanged(tests.hasSuffix("\n") ? tests : tests + "\n", to: testsFile)
        try? FileManager.default.removeItem(at: eventsFile)
    }

    private func writeIfChanged(_ content: String, to url: URL) throws {
        let data = Data(content.utf8)
        if let existing = try? Data(contentsOf: url), existing == data { return }
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: url, options: .atomic)
    }
}
