import SwiftData
import SwiftUI

/// Ajustes y cuentas (boceto 04): mentor, entorno de Swift y privacidad.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var modelContext
    @AppStorage(MentorPreferences.enabledKey) private var mentorEnabled = false
    @State private var showsDeleteConfirmation = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Elige tu mentor").font(.largeTitle.bold())
                    Text("El mentor es opcional. Los tests y tu progreso funcionan siempre sin IA.")
                        .foregroundStyle(.secondary)
                }

                appleIntelligenceCard
                laterProviderCard(
                    title: "ChatGPT",
                    symbol: "bubble.left.and.text.bubble.right",
                    detail: "Inicio de sesión con tu cuenta. Pendiente de validar el acceso para apps open source."
                )
                laterProviderCard(
                    title: "GitHub Copilot",
                    symbol: "chevron.left.forwardslash.chevron.right",
                    detail: "Vinculación mediante inicio de sesión oficial."
                )
                laterProviderCard(
                    title: "Otros proveedores / IA local",
                    symbol: "cpu",
                    detail: "API propia (Claude, Gemini) o modelos locales como Ollama."
                )

                toolchainCard
                privacyCard
                signatureFooter
            }
            .padding(24)
            .frame(maxWidth: 820, alignment: .leading)
        }
        .navigationTitle("Ajustes")
        .confirmationDialog("¿Borrar todo el progreso?", isPresented: $showsDeleteConfirmation) {
            Button("Borrar progreso", role: .destructive) {
                ProgressStore(context: modelContext).deleteAll()
            }
        } message: {
            Text("Se eliminarán tu código guardado, intentos y retos completados de este Mac. No se puede deshacer.")
        }
    }

    private var appleIntelligenceCard: some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "apple.intelligence")
                    .font(.title)
                    .frame(width: 44, height: 44)
                    .background(.tint.opacity(0.15), in: .rect(cornerRadius: 10))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text("Apple Intelligence").font(.title3.bold())
                        availabilityBadge
                    }
                    Text("Se ejecuta en tu Mac: tu código no sale del dispositivo y no necesitas cuenta.")
                        .foregroundStyle(.secondary)
                    Toggle("Usar como mentor", isOn: $mentorEnabled)
                        .toggleStyle(.switch)
                        .disabled(!isMentorAvailable && !mentorEnabled)
                        .accessibilityIdentifier("mentorToggle")
                    if case .unavailable(let reason) = model.mentor.availability() {
                        Text(reason).font(.callout).foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    private var isMentorAvailable: Bool {
        model.mentor.availability() == .available
    }

    private var availabilityBadge: some View {
        Text(isMentorAvailable
             ? LocalizedStringResource("COMPATIBLE", comment: "Uppercase badge: Apple Intelligence is supported on this Mac")
             : LocalizedStringResource("NO DISPONIBLE", comment: "Uppercase badge: Apple Intelligence is not available"))
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(isMentorAvailable ? .green : .secondary)
            .background((isMentorAvailable ? Color.green : Color.secondary).opacity(0.15), in: .capsule)
    }

    private func laterProviderCard(title: LocalizedStringResource, symbol: String, detail: LocalizedStringResource) -> some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: symbol)
                    .font(.title2)
                    .frame(width: 44, height: 44)
                    .background(.quaternary, in: .rect(cornerRadius: 10))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title).font(.title3.bold())
                    Text(detail).foregroundStyle(.secondary)
                }
                Spacer()
                Text("FASE POSTERIOR")
                    .font(.caption2.weight(.bold))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(.quaternary, in: .capsule)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var toolchainCard: some View {
        Card {
            Text("Entorno de Swift").font(.headline)
            switch model.toolchainStatus {
            case .checking:
                HStack {
                    ProgressView().controlSize(.small)
                    Text("Buscando el toolchain de Swift…")
                }
            case .ready(let version):
                Label("Swift \(version.description) listo para ejecutar tests", systemImage: "checkmark.seal.fill")
                    .foregroundStyle(.green)
            case .unavailable(let reason):
                Label(reason, systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
            }
            Button("Comprobar de nuevo", systemImage: "arrow.clockwise") {
                Task { await model.checkToolchain() }
            }
        }
    }

    private var privacyCard: some View {
        Card {
            Text("Privacidad y control").font(.headline)
            Text("Los tests se ejecutan en tu Mac. Solo el enunciado, tu código y los resultados de los tests se envían al mentor, y únicamente cuando pides una revisión.")
            Text("Puedes desactivar el mentor y seguir practicando sin IA.")
                .foregroundStyle(.green)
            Button("Borrar progreso local…", systemImage: "trash", role: .destructive) {
                showsDeleteConfirmation = true
            }
        }
    }

    /// Firma del autor y del estudio al pie de los Ajustes, igual que en el resto de apps del estudio.
    private var signatureFooter: some View {
        VStack(spacing: 10) {
            Divider().opacity(0.55)
            HStack(spacing: 8) {
                Text("Hecho por Raul Gallego en")
                Image(.kontrolStudioLogo)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 22, height: 30)
                    .clipShape(.rect(cornerRadius: 4, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 4, style: .continuous).stroke(.white.opacity(0.10)))
                    .accessibilityHidden(true)
                    .help("Kontrol App Studio")
                Text("Kontrol App Studio")
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(.secondary)
            .accessibilityElement(children: .combine)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.top, 8)
    }
}
