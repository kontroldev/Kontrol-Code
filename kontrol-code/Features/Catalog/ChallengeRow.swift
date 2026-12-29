import SwiftUI

/// Fila de reto usada en Inicio, Retos y Mi progreso.
struct ChallengeRow: View {
    let challenge: Challenge
    let status: ProgressStatus

    var body: some View {
        HStack(spacing: 12) {
            Text(challenge.number.formatted(.number.precision(.integerLength(2))))
                .font(.callout.monospacedDigit())
                .foregroundStyle(.secondary)
                .frame(minWidth: 24, alignment: .leading)
            VStack(alignment: .leading, spacing: 2) {
                Text(challenge.title).font(.body.weight(.semibold))
                Text(challenge.summary)
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 12)
            Text(challenge.difficulty.title)
                .foregroundStyle(.secondary)
                .frame(minWidth: 100, alignment: .leading)
            StatusLabel(status: status)
                .frame(minWidth: 120, alignment: .leading)
        }
        .padding(.vertical, 4)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .accessibilityHint("Abre el reto")
    }
}
