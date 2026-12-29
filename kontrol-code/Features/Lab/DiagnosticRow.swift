import SwiftUI

/// Fila con un error o aviso del compilador.
struct DiagnosticRow: View {
    let diagnostic: CompilerDiagnostic

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Image(systemName: diagnostic.severity == .error ? "xmark.octagon.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(diagnostic.severity == .error ? .red : .orange)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(location).font(.caption).foregroundStyle(.secondary)
                Text(diagnostic.message).textSelection(.enabled)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var location: LocalizedStringResource {
        switch diagnostic.source {
        case .solution:
            LocalizedStringResource("Solution.swift · línea \(diagnostic.line)",
                                    comment: "Compiler message location in the learner's file. The variable is the line number.")
        case .tests:
            LocalizedStringResource("Tests del reto · línea \(diagnostic.line)",
                                    comment: "Compiler message location in the challenge's test file. The variable is the line number.")
        case .other:
            LocalizedStringResource("Línea \(diagnostic.line)", comment: "Compiler message location. The variable is the line number.")
        }
    }
}
