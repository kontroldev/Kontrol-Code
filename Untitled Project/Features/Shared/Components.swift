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

struct DifficultyBadge: View {
    let difficulty: ChallengeDifficulty

    var body: some View {
        Text(difficulty.badgeTitle)
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(.tint)
            .background(.tint.opacity(0.15), in: .capsule)
            .accessibilityLabel(Text("Dificultad: \(String(localized: difficulty.title))",
                                     comment: "VoiceOver label for the difficulty badge. The variable is the difficulty level."))
    }
}

struct StatusLabel: View {
    let status: ProgressStatus

    var body: some View {
        Label {
            Text(status.title)
        } icon: {
            Image(systemName: symbol)
        }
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
            Label(String(localized: "Mac local", comment: "Sidebar footer: everything runs on this Mac"), systemImage: "circle.fill")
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

    private var toolchainText: LocalizedStringResource {
        switch toolchain {
        case .checking: LocalizedStringResource("Buscando Swift…", comment: "Sidebar footer while looking for the Swift toolchain")
        case .ready(let version):
            LocalizedStringResource("Swift \(version.description)", comment: "Sidebar footer. The variable is the installed Swift version.")
        case .unavailable: LocalizedStringResource("Swift no disponible", comment: "Sidebar footer when Swift is not available")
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
