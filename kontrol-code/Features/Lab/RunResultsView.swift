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
                        .foregroundStyle(report.outcome == .passed ? .primary : .secondary)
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
            OutcomeHeadline(report: report)
                .font(.callout.weight(.semibold))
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
                ForEach(report.diagnostics.enumerated(), id: \.offset) { _, diagnostic in
                    DiagnosticRow(diagnostic: diagnostic)
                }
            }
        case .toolchainUnavailable(let reason), .infrastructureError(let reason):
            Text(reason).font(.callout)
        case .timedOut:
            Text("Revisa si hay un bucle infinito o una espera que nunca termina.")
                .font(.callout)
            testList(report.tests)
        case .outputLimitExceeded:
            Text("Revisa si hay un `print` dentro de un bucle que no termina.")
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
