import Foundation
import Testing
@testable import KontrolCode

@Suite("Detección del toolchain")
struct ToolchainLocatorTests {
    let home = URL(filePath: "/Users/alumna")
    let xcrunSwift = "/Applications/Xcode.app/usr/bin/swift"

    private func locator(executor: FakeProcessExecutor, existing: Set<String>) -> ToolchainLocator {
        ToolchainLocator(executor: executor, environment: [:], homeDirectory: home,
                         fileExists: { existing.contains($0) })
    }

    @Test("Usa el swift que indica xcrun si la versión es compatible")
    func findsXcrunSwift() async throws {
        let swiftPath = xcrunSwift
        let executor = FakeProcessExecutor { executable, arguments in
            if arguments == ["--find", "swift"] {
                return ProcessResult(exitCode: 0, output: swiftPath + "\n", timedOut: false)
            }
            return ProcessResult(exitCode: 0, output: "Apple Swift version 6.2 (swiftlang)", timedOut: false)
        }
        let toolchain = try await locator(executor: executor, existing: ["/usr/bin/xcrun", swiftPath]).locate()
        #expect(toolchain.swiftExecutable.path(percentEncoded: false) == swiftPath)
        #expect(toolchain.version.description == "6.2.0")
    }

    @Test("Rechaza versiones anteriores a Swift 6")
    func rejectsOldVersion() async {
        let swiftPath = xcrunSwift
        let executor = FakeProcessExecutor { _, arguments in
            arguments == ["--find", "swift"]
                ? ProcessResult(exitCode: 0, output: swiftPath, timedOut: false)
                : ProcessResult(exitCode: 0, output: "Apple Swift version 5.10", timedOut: false)
        }
        await #expect(throws: ToolchainError.unsupportedVersion(SwiftVersion(major: 5, minor: 10, patch: 0))) {
            try await locator(executor: executor, existing: ["/usr/bin/xcrun", swiftPath]).locate()
        }
    }

    @Test("Informa de que no hay Swift si no existe xcrun ni Swiftly")
    func notFound() async {
        let executor = FakeProcessExecutor { _, _ in ProcessResult(exitCode: 1, output: "", timedOut: false) }
        await #expect(throws: ToolchainError.notFound) {
            try await locator(executor: executor, existing: []).locate()
        }
        #expect(executor.calls.isEmpty)
    }

    @Test("Recurre a Swiftly cuando xcrun no encuentra swift")
    func fallsBackToSwiftly() async throws {
        let swiftly = "/Users/alumna/.swiftly/bin/swift"
        let executor = FakeProcessExecutor { executable, arguments in
            if arguments == ["--find", "swift"] {
                return ProcessResult(exitCode: 1, output: "xcrun: error", timedOut: false)
            }
            return ProcessResult(exitCode: 0, output: "Swift version 6.0.3 (swift-6.0.3-RELEASE)", timedOut: false)
        }
        let toolchain = try await locator(executor: executor, existing: ["/usr/bin/xcrun", swiftly]).locate()
        #expect(toolchain.swiftExecutable.path(percentEncoded: false) == swiftly)
    }

    @Test("Falla si no puede leer la versión")
    func unreadableVersion() async {
        let swiftPath = xcrunSwift
        let executor = FakeProcessExecutor { _, arguments in
            arguments == ["--find", "swift"]
                ? ProcessResult(exitCode: 0, output: swiftPath, timedOut: false)
                : ProcessResult(exitCode: 0, output: "???", timedOut: false)
        }
        await #expect(throws: ToolchainError.unreadableVersion) {
            try await locator(executor: executor, existing: ["/usr/bin/xcrun", swiftPath]).locate()
        }
    }
}

@Suite("Entorno de los procesos hijos")
struct ChildEnvironmentTests {
    @Test("No hereda variables con credenciales del usuario")
    func minimalEnvironment() {
        let env = ChallengeRunner.childEnvironment(
            homeDirectory: URL(filePath: "/Users/alumna"),
            parentEnvironment: ["OPENAI_API_KEY": "secreto", "GITHUB_TOKEN": "x", "DEVELOPER_DIR": "/Xcode"]
        )
        #expect(env["OPENAI_API_KEY"] == nil)
        #expect(env["GITHUB_TOKEN"] == nil)
        #expect(env["DEVELOPER_DIR"] == "/Xcode")
        #expect(env["HOME"] == "/Users/alumna")
        #expect(Set(env.keys) == ["PATH", "HOME", "TMPDIR", "LANG", "NO_COLOR", "DEVELOPER_DIR"])
    }
}
