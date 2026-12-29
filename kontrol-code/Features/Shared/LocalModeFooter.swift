import SwiftUI

/// Pie de la barra lateral: recuerda que todo ocurre en el Mac.
struct LocalModeFooter: View {
    let toolchain: ToolchainStatus

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 4) {
                Image(systemName: "circle.fill")
                    .font(.system(size: 6))
                    .foregroundStyle(.green)
                    .accessibilityHidden(true)
                Text("Mac local", comment: "Sidebar footer: everything runs on this Mac")
            }
            .font(.caption.weight(.semibold))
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
