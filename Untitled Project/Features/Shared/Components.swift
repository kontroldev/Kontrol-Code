import SwiftUI

/// Contenedor con el estilo de tarjeta de los bocetos.
struct Card<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.background.secondary, in: .rect(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12).strokeBorder(.separator)
        }
    }
}

/// Etiqueta en mayúsculas pequeñas usada como título de tarjeta.
struct CardLabel: View {
    let text: String

    var body: some View {
        Text(text.uppercased())
            .font(.caption.weight(.semibold))
            .foregroundStyle(.secondary)
            .accessibilityAddTraits(.isHeader)
    }
}

struct DifficultyBadge: View {
    let difficulty: ChallengeDifficulty

    var body: some View {
        Text(difficulty.title.uppercased())
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(.tint)
            .background(.tint.opacity(0.15), in: .capsule)
            .accessibilityLabel("Dificultad: \(difficulty.title)")
    }
}

struct StatusLabel: View {
    let status: ProgressStatus

    var body: some View {
        Label(status.title, systemImage: symbol)
            .font(.callout.weight(.medium))
            .foregroundStyle(color)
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

/// Pie de la barra lateral: recuerda que todo ocurre en el Mac.
struct LocalModeFooter: View {
    let toolchain: ToolchainStatus

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Label("Mac local", systemImage: "circle.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.green)
                .labelStyle(TightLabelStyle())
            Text("Sin servidor propio")
                .font(.caption2)
                .foregroundStyle(.secondary)
            Text(toolchainText)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .accessibilityElement(children: .combine)
    }

    private var toolchainText: String {
        switch toolchain {
        case .checking: "Buscando Swift…"
        case .ready(let version): "Swift \(version)"
        case .unavailable: "Swift no disponible"
        }
    }
}

private struct TightLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 4) {
            configuration.icon.imageScale(.small).font(.system(size: 6))
            configuration.title
        }
    }
}
