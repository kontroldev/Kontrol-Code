import Foundation

/// Extrae diagnósticos `archivo:línea:columna: error: mensaje` de la salida de `swift build`.
nonisolated enum DiagnosticsParser {
    static func parse(_ output: String) -> [CompilerDiagnostic] {
        let pattern = /^(?<file>[^:\n]+):(?<line>\d+):(?<column>\d+): (?<severity>error|warning): (?<message>.+)$/
        var seen = Set<CompilerDiagnostic>()
        var result: [CompilerDiagnostic] = []

        for rawLine in OutputSanitizer.stripANSI(output).split(separator: "\n") {
            let line = rawLine.trimmingCharacters(in: .whitespaces)
            guard let match = line.wholeMatch(of: pattern),
                  let lineNumber = Int(match.line),
                  let column = Int(match.column),
                  let severity = CompilerDiagnostic.Severity(rawValue: String(match.severity)) else { continue }

            let diagnostic = CompilerDiagnostic(
                source: source(for: String(match.file)),
                line: lineNumber,
                column: column,
                severity: severity,
                message: String(match.message).trimmingCharacters(in: .whitespaces)
            )
            if seen.insert(diagnostic).inserted {
                result.append(diagnostic)
            }
        }
        return result
    }

    private static func source(for path: String) -> CompilerDiagnostic.Source {
        if path.hasSuffix("Sources/Solution/Solution.swift") { return .solution }
        if path.hasSuffix("Tests/SolutionTests/SolutionTests.swift") { return .tests }
        return .other
    }
}
