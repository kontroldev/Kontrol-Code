import SwiftUI

struct StatusLabel: View {
    let status: ProgressStatus

    var body: some View {
        // El color va solo en el icono: el verde sobre fondo claro no alcanza el contraste
        // mínimo para texto (WCAG AA 4,5:1).
        Label {
            Text(status.title)
                .foregroundStyle(status == .available ? .secondary : .primary)
        } icon: {
            Image(systemName: symbol)
                .foregroundStyle(color)
        }
        .font(.callout.weight(.medium))
        .labelStyle(.titleAndIcon)
    }

    private var symbol: String {
        switch status {
        case .available: "circle"
        case .inProgress: "circle.lefthalf.filled"
        case .completed: "checkmark.circle.fill"
        }
    }

    private var color: Color {
        switch status {
        case .available: .secondary
        case .inProgress: .accentColor
        case .completed: .green
        }
    }
}
