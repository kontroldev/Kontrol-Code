import SwiftUI

/// Panel izquierdo del laboratorio: enunciado, objetivos y pistas reveladas.
///
/// Es una vista independiente que no recibe el código del editor: así SwiftUI no la vuelve a
/// evaluar con cada pulsación, solo cuando cambia el reto o el número de pistas visibles.
struct ChallengeStatementPanel: View {
    let challenge: Challenge
    let revealedHints: Int

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Enunciado").font(.title2.bold())
                    MarkdownView(blocks: challenge.statementBlocks)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Objetivos").font(.headline)
                        ForEach(challenge.objectives.enumerated(), id: \.offset) { _, objective in
                            Label(objective, systemImage: "target")
                        }
                    }

                    if revealedHints > 0 {
                        hintsSection
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .onChange(of: revealedHints) { _, newValue in
                // Lleva la vista a la pista recién revelada para que no quede fuera de pantalla.
                withAnimation { proxy.scrollTo(HintAnchor(index: newValue - 1), anchor: .bottom) }
            }
        }
        .background(.background.secondary, in: .rect(cornerRadius: 12))
    }

    private struct HintAnchor: Hashable {
        let index: Int
    }

    private var hintsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Pistas").font(.headline)
            ForEach(challenge.hints.prefix(revealedHints).enumerated(), id: \.offset) { index, hint in
                VStack(alignment: .leading, spacing: 2) {
                    Text(index == 0
                         ? LocalizedStringResource("Pista conceptual", comment: "Title of the first, conceptual hint")
                         : LocalizedStringResource("Pista \(index + 1)", comment: "Title of a later hint. The variable is the hint number."))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.tint)
                    Text(hint).fixedSize(horizontal: false, vertical: true)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(.tint.opacity(0.08), in: .rect(cornerRadius: 8))
                .id(HintAnchor(index: index))
            }
            if revealedHints >= challenge.hints.count {
                Text("Ya has visto todas las pistas. La solución completa no se muestra: ¡tú puedes!")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
