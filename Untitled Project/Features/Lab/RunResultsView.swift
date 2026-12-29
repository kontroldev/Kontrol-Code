import SwiftUI

/// Panel "Resultados de Swift Testing" del laboratorio.
struct RunResultsView: View {
    let report: RunReport?
    let isRunning: Bool
    let isOutdated: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Resultados de Swift Testing").font(.headline)
                Spacer()
                if let report, !isRunning {
                    Text(report.scoreText)
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(report.outcome == .passed ? .green : .secondary)
                        .accessibilityIdentifier("scoreText")
                }
            }

            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    content
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(12)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Resultados de los tests")
    }

    @ViewBuilder
    private var content: some View {
        if isRunning {
            HStack(spacing: 8) {
                ProgressView().controlSize(.small)
                Text("Compilando y ejecutando los tests en tu Mac… La primera vez puede tardar un poco.")
                    .foregroundStyle(.secondary)
            }
        } else if let report {
            if isOutdated {
                Label("Has cambiado el código desde la última ejecución.", systemImage: "pencil.circle")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            Text(report.headline)
                .font(.callout.weight(.semibold))
                .foregroundStyle(report.outcome == .passed ? .green : .primary)
            details(for: report)
        } else {
            Text("Pulsa «Ejecutar tests» (⌘R) para comprobar tu solución.")
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private func details(for report: RunReport) -> some View {
        switch report.outcome {
        case .compilationFailed:
            if report.diagnostics.isEmpty {
                logView(report.log)
            } else {
                if report.diagnostics.contains(where: { $0.source == .tests }) {
                    Text("Los tests no encuentran lo que esperan: revisa que respetas los nombres y la firma pedidos.")
                        .font(.callout)
                        .foregroundStyle(.secondary)
                }
                ForEach(Array(report.diagnostics.enumerated()), id: \.offset) { _, diagnostic in
                    DiagnosticRow(diagnostic: diagnostic)
                }
            }
        case .toolchainUnavailable(let reason), .infrastructureError(let reason):
            Text(reason).font(.callout)
        case .timedOut:
            Text("Revisa si hay un bucle infinito o una espera que nunca termina.")
                .font(.callout)
            testList(report.tests)
        case .crashed:
            Text("Algo detuvo el programa (por ejemplo, un índice fuera de rango o un desempaquetado forzado de nil).")
                .font(.callout)
            testList(report.tests)
            if !report.log.isEmpty { logView(report.log) }
        case .passed, .testsFailed:
            testList(report.tests)
        }
    }

    private func testList(_ tests: [TestCaseResult]) -> some View {
        ForEach(tests) { test in
            TestRow(test: test)
        }
    }

    private func logView(_ log: String) -> some View {
        Text(log)
            .font(.system(.caption, design: .monospaced))
            .textSelection(.enabled)
            .padding(8)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: 6))
    }
}

private struct TestRow: View {
    let test: TestCaseResult

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Label(test.name, systemImage: symbol)
                .foregroundStyle(color)
            ForEach(Array(test.messages.enumerated()), id: \.offset) { _, message in
                Text(message)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
                    .padding(.leading, 24)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Text("\(String(localized: statusText)): \(test.name)",
                                 comment: "VoiceOver label for a test row. The first variable is the test status; the second is the test name."))
    }

    private var symbol: String {
        switch test.status {
        case .passed: "checkmark.circle.fill"
        case .failed: "xmark.circle.fill"
        case .skipped: "minus.circle"
        case .notFinished: "exclamationmark.triangle.fill"
        }
    }

    private var color: Color {
        switch test.status {
        case .passed: .green
        case .failed: .red
        case .skipped: .secondary
        case .notFinished: .orange
        }
    }

    private var statusText: LocalizedStringResource {
        switch test.status {
        case .passed: LocalizedStringResource("Correcto", comment: "Test status for VoiceOver: passed")
        case .failed: LocalizedStringResource("Falla", comment: "Test status for VoiceOver: failed")
        case .skipped: LocalizedStringResource("Omitido", comment: "Test status for VoiceOver: skipped")
        case .notFinished: LocalizedStringResource("No terminó", comment: "Test status for VoiceOver: started but did not finish")
        }
    }
}

private struct DiagnosticRow: View {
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
