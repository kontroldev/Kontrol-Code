import SwiftUI

/// Etiqueta en mayúsculas pequeñas usada como título de tarjeta.
/// El texto se escribe ya en mayúsculas para que cada idioma decida su forma.
struct CardLabel: View {
    let text: LocalizedStringResource

    var body: some View {
        Text(text)
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .accessibilityAddTraits(.isHeader)
    }
}
