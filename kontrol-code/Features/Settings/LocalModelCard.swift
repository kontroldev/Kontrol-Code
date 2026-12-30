import SwiftUI

/// Tarjeta del mentor con un modelo local (LM Studio, Ollama…): servidor, modelo y activación.
struct LocalModelCard: View {
    let availability: MentorAvailability?
    @Binding var isSelected: Bool
    /// Se llama al cambiar el modelo o el servidor, para refrescar la disponibilidad.
    let onConfigurationChanged: () -> Void

    @AppStorage(MentorPreferences.localModelKey) private var model = ""
    @AppStorage(MentorPreferences.localBaseURLKey) private var baseURL = ""
    @State private var errorMessage: String?
    @State private var detectedModels: [String] = []
    @State private var isDetectingModels = false

    private var isReady: Bool { availability == .available }

    var body: some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: "desktopcomputer")
                    .font(.title2)
                    .frame(width: 44, height: 44)
                    .background(.quaternary, in: .rect(cornerRadius: 10))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(MentorProviderKind.localModel.displayName).font(.title3.bold())
                        badge
                    }
                    Text("Usa un modelo descargado en tu Mac con LM Studio u Ollama. Es gratis, funciona sin conexión y no necesita cuenta. Necesita un Mac con Apple Silicon y memoria suficiente para el modelo.")
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Label {
                        Text("Las revisiones las hace el modelo de tu Mac: no se envía nada a Internet mientras el servidor sea local.")
                    } icon: {
                        Image(systemName: "lock.shield.fill").foregroundStyle(.green)
                    }
                    .font(.callout)
                    .fixedSize(horizontal: false, vertical: true)

                    serverRow
                    modelRow
                    if let errorMessage {
                        Text(errorMessage).font(.callout).foregroundStyle(.red)
                    }

                    Toggle("Usar como mentor", isOn: $isSelected)
                        .toggleStyle(.switch)
                        .disabled(!isReady && !isSelected)
                        .accessibilityIdentifier("mentorToggle.localModel")
                    if isSelected, case .unavailable(let reason) = availability {
                        Text(reason).font(.callout).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .onChange(of: model) { onConfigurationChanged() }
        .onChange(of: baseURL) {
            detectedModels = []
            onConfigurationChanged()
        }
    }

    private var serverRow: some View {
        VStack(alignment: .leading, spacing: 6) {
            LabeledContent("Servidor") {
                TextField("Servidor", text: $baseURL, prompt: Text(verbatim: MentorPreferences.defaultLocalBaseURL))
                    .labelsHidden()
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 260)
                    .autocorrectionDisabled()
            }
            Text("LM Studio: abre la pestaña Developer y pulsa Start Server. Ollama: usa `http://localhost:11434/v1`.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var modelRow: some View {
        LabeledContent("Modelo") {
            HStack {
                TextField("Modelo", text: $model, prompt: Text("Nombre del modelo"))
                    .labelsHidden()
                    .textFieldStyle(.roundedBorder)
                    .frame(maxWidth: 260)
                    .autocorrectionDisabled()
                if detectedModels.isEmpty {
                    Button("Detectar modelos", systemImage: "magnifyingglass") { detectModels() }
                        .disabled(isDetectingModels)
                    if isDetectingModels {
                        ProgressView().controlSize(.small)
                    }
                } else {
                    Menu("Elegir") {
                        ForEach(detectedModels, id: \.self) { name in
                            Button(name) { model = name }
                        }
                    }
                    .fixedSize()
                }
            }
        }
    }

    private func detectModels() {
        isDetectingModels = true
        errorMessage = nil
        Task {
            defer { isDetectingModels = false }
            do {
                let models = try await LocalModelMentor.fetchModels(baseURL: MentorPreferences.localBaseURL())
                detectedModels = models
                if models.isEmpty {
                    errorMessage = String(localized: "El servidor no tiene ningún modelo disponible. Descarga uno en LM Studio u Ollama.",
                                          comment: "Settings: the local server answered but lists no models. LM Studio and Ollama are app names.")
                } else if model.isEmpty, let first = models.first {
                    model = first
                }
            } catch let error as MentorError {
                // Aquí no se está generando una revisión: se muestra solo el motivo.
                switch error {
                case .generationFailed(let detail), .unavailable(let detail): errorMessage = detail
                }
            } catch {
                errorMessage = String(describing: error)
            }
        }
    }

    private var badge: some View {
        Text(isReady
             ? LocalizedStringResource("LISTO", comment: "Uppercase badge: the local AI model is configured")
             : LocalizedStringResource("SIN CONFIGURAR", comment: "Uppercase badge: no local AI model chosen yet"))
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(isReady ? .primary : .secondary)
            .background((isReady ? Color.green : Color.secondary).opacity(0.2), in: .capsule)
    }
}

#Preview {
    LocalModelCard(availability: .unavailable(reason: ""), isSelected: .constant(false), onConfigurationChanged: {})
        .padding()
        .frame(width: 820)
}
