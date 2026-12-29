import SwiftUI

/// Titular del resultado de una ejecución. Cuando todo pasa se marca con un icono verde;
/// el texto conserva el color principal para mantener el contraste.
struct OutcomeHeadline: View {
    let report: RunReport

    var body: some View {
        if report.outcome == .passed {
            Label {
                Text(report.headline)
            } icon: {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            }
        } else {
            Text(report.headline)
        }
    }
}
