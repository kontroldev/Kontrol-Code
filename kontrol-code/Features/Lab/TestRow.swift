import SwiftUI

/// Fila con el resultado de un test y sus mensajes de fallo.
struct TestRow: View {
    let test: TestCaseResult

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            // El color va solo en el icono para mantener el contraste del texto.
            Label {
                Text(test.name)
            } icon: {
                Image(systemName: symbol)
                    .foregroundStyle(color)
            }
            ForEach(test.messages.enumerated(), id: \.offset) { _, message in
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
