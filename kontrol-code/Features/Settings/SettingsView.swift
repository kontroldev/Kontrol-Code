import OSLog
import SwiftData
import SwiftUI

/// Ajustes y cuentas (boceto 04): mentor, entorno de Swift y privacidad.
struct SettingsView: View {
    @Environment(AppModel.self) private var model
    @Environment(\.modelContext) private var modelContext
    @AppStorage(MentorPreferences.enabledKey) private var mentorEnabled = false
    @AppStorage(MentorPreferences.providerKey) private var providerRawValue = MentorProviderKind.appleIntelligence.rawValue
    @State private var showsDeleteConfirmation = false
    /// Se guarda en estado y se refresca al volver a la app: la disponibilidad puede cambiar
    /// mientras está abierta (p. ej. al activar Apple Intelligence o al guardar una clave).
    @State private var availabilities: [MentorProviderKind: MentorAvailability] = [:]
    @Environment(\.scenePhase) private var scenePhase

    private var mentorAvailability: MentorAvailability? { availabilities[.appleIntelligence] }

    /// Solo hay un mentor activo: activar uno lo elige; desactivarlo apaga el mentor.
    private func selection(for kind: MentorProviderKind) -> Binding<Bool> {
        Binding {
            mentorEnabled && providerRawValue == kind.rawValue
        } set: { isOn in
            if isOn {
                providerRawValue = kind.rawValue
                mentorEnabled = true
            } else if providerRawValue == kind.rawValue {
                mentorEnabled = false
            }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Elige tu mentor").font(.largeTitle.bold())
                    Text("El mentor es opcional. Los tests y tu progreso funcionan siempre sin IA.")
                        .foregroundStyle(.secondary)
                }

                appleIntelligenceCard
                ForEach(MentorProviderKind.allCases.filter(\.isRemote)) { kind in
                    RemoteMentorCard(
                        kind: kind,
                        availability: availabilities[kind],
                        isSelected: selection(for: kind),
                        credentials: model.credentials,
                        githubLoginController: kind == .githubModels ? model.githubLogin : nil,
                        onCredentialsChanged: refreshMentorAvailability
                    )
                }
                laterProviderCard(
                    title: "Otros proveedores / IA local",
                    symbol: "cpu",
                    detail: "Gemini o modelos locales como Ollama."
                )

                toolchainCard
                privacyCard
                signatureFooter
            }
            .padding(24)
            .frame(maxWidth: 820, alignment: .leading)
        }
        .navigationTitle("Ajustes")
        .onAppear { refreshMentorAvailability() }
        // Un login con GitHub puede terminar aunque Ajustes no estuviera visible.
        .onChange(of: model.githubLogin.completedLogins) { refreshMentorAvailability() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { refreshMentorAvailability() }
        }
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
                    Toggle("Usar como mentor", isOn: selection(for: .appleIntelligence))
                        .toggleStyle(.switch)
                        .disabled(!isMentorAvailable && !selection(for: .appleIntelligence).wrappedValue)
                        .accessibilityIdentifier("mentorToggle")
                    if case .unavailable(let reason) = mentorAvailability {
                        Text(reason).font(.callout).foregroundStyle(.secondary)
                    }
                }
            }
        }
    }

    private var isMentorAvailable: Bool {
        mentorAvailability == .available
    }

    private func refreshMentorAvailability() {
        availabilities = Dictionary(uniqueKeysWithValues: MentorProviderKind.allCases.map {
            ($0, model.mentor(for: $0).availability())
        })
        let github = availabilities[.githubModels] == .available
        MentorDiagnostics.mentor.info("availability refrescada githubModels=\(github ? "available" : "unavailable", privacy: .public)")
    }

    private var availabilityBadge: some View {
        Text(isMentorAvailable
             ? LocalizedStringResource("COMPATIBLE", comment: "Uppercase badge: Apple Intelligence is supported on this Mac")
             : LocalizedStringResource("NO DISPONIBLE", comment: "Uppercase badge: Apple Intelligence is not available"))
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(isMentorAvailable ? .primary : .secondary)
            .background((isMentorAvailable ? Color.green : Color.secondary).opacity(0.2), in: .capsule)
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
                Label {
                    Text("Swift \(version.description) listo para ejecutar tests")
                } icon: {
                    Image(systemName: "checkmark.seal.fill").foregroundStyle(.green)
                }
            case .unavailable(let reason):
                Label {
                    Text(reason)
                } icon: {
                    Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.orange)
                }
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
            Label {
                Text("Puedes desactivar el mentor y seguir practicando sin IA.")
            } icon: {
                Image(systemName: "checkmark.shield.fill").foregroundStyle(.green)
            }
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
