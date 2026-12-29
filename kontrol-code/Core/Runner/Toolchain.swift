import Foundation

/// Versión semántica de Swift (p. ej. 6.4.4).
nonisolated struct SwiftVersion: Sendable, Comparable, CustomStringConvertible {
    var major: Int
    var minor: Int
    var patch: Int

    static let minimumSupported = SwiftVersion(major: 6, minor: 0, patch: 0)

    var description: String { "\(major).\(minor).\(patch)" }

    static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.major, lhs.minor, lhs.patch) < (rhs.major, rhs.minor, rhs.patch)
    }

    /// Lee la salida de `swift --version`, tanto de Xcode ("Apple Swift version 6.4.4 (…)")
    /// como de toolchains de swift.org/Swiftly ("Swift version 6.0.3 (swift-6.0.3-RELEASE)").
    static func parse(versionOutput: String) -> SwiftVersion? {
        let pattern = /Swift version (?<major>\d+)\.(?<minor>\d+)(?:\.(?<patch>\d+))?/
        guard let match = versionOutput.firstMatch(of: pattern),
              let major = Int(match.major),
              let minor = Int(match.minor) else { return nil }
        let patch = match.patch.flatMap { Int($0) } ?? 0
        return SwiftVersion(major: major, minor: minor, patch: patch)
    }
}

nonisolated struct Toolchain: Sendable, Equatable {
    var swiftExecutable: URL
    var version: SwiftVersion
}

nonisolated enum ToolchainError: Error, Equatable, Sendable, CustomStringConvertible {
    case notFound
    case unreadableVersion
    case unsupportedVersion(SwiftVersion)

    var description: String {
        switch self {
        case .notFound:
            String(localized: "No se encontró Swift. Instala Xcode o las Command Line Tools (xcode-select --install).",
                   comment: "Error shown when Swift is not installed. Keep the command in parentheses unchanged.")
        case .unreadableVersion:
            String(localized: "No se pudo leer la versión de Swift instalada.",
                   comment: "Error shown when the installed Swift version cannot be determined")
        case .unsupportedVersion(let version):
            String(localized: "Kontrol Code necesita Swift \(SwiftVersion.minimumSupported.description) o posterior; se encontró \(version.description).",
                   comment: "Error shown when Swift is too old. The first variable is the minimum supported version (e.g. 6.0.0); the second is the installed version.")
        }
    }
}

/// Localiza el ejecutable `swift`: primero el toolchain activo de Xcode (`xcrun`) y, si no
/// existe, una instalación de Swiftly.
nonisolated struct ToolchainLocator: Sendable {
    var executor: any ProcessExecuting
    var environment: [String: String]
    var homeDirectory: URL = FileManager.default.homeDirectoryForCurrentUser
    var fileExists: @Sendable (String) -> Bool = { FileManager.default.isExecutableFile(atPath: $0) }

    func locate() async throws -> Toolchain {
        let candidates = await candidatePaths()
        guard !candidates.isEmpty else { throw ToolchainError.notFound }

        var lastError = ToolchainError.notFound
        for candidate in candidates {
            let result = try await executor.run(
                executable: candidate,
                arguments: ["--version"],
                workingDirectory: FileManager.default.temporaryDirectory,
                environment: environment,
                timeout: .seconds(20)
            )
            guard result.exitCode == 0, let version = SwiftVersion.parse(versionOutput: result.output) else {
                lastError = .unreadableVersion
                continue
            }
            guard version >= .minimumSupported else {
                lastError = .unsupportedVersion(version)
                continue
            }
            return Toolchain(swiftExecutable: candidate, version: version)
        }
        throw lastError
    }

    private func candidatePaths() async -> [URL] {
        var paths: [URL] = []
        if fileExists("/usr/bin/xcrun"),
           let result = try? await executor.run(
               executable: URL(filePath: "/usr/bin/xcrun"),
               arguments: ["--find", "swift"],
               workingDirectory: FileManager.default.temporaryDirectory,
               environment: environment,
               timeout: .seconds(20)
           ),
           result.exitCode == 0 {
            let path = result.output.trimmingCharacters(in: .whitespacesAndNewlines)
                .split(separator: "\n").last.map(String.init) ?? ""
            if fileExists(path) { paths.append(URL(filePath: path)) }
        }
        let swiftly = homeDirectory.appending(path: ".swiftly/bin/swift").path(percentEncoded: false)
        if fileExists(swiftly) { paths.append(URL(filePath: swiftly)) }
        return paths
    }
}
