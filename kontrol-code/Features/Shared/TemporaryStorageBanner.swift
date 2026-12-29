import SwiftUI

/// Aviso visible cuando el almacén de progreso no se pudo abrir y se trabaja en memoria.
struct TemporaryStorageBanner: View {
    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(.orange)
                .accessibilityHidden(true)
            Text("No se pudo abrir tu progreso guardado. Puedes seguir practicando, pero los cambios de esta sesión no se guardarán.")
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.callout)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.orange.opacity(0.12))
        .accessibilityElement(children: .combine)
    }
}
