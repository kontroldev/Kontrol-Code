import SwiftUI

/// Tarjeta de un proveedor externo de mentoría: clave en el Llavero, modelo y activación.
struct RemoteMentorCard: View {
    let kind: MentorProviderKind
    let availability: MentorAvailability?
    @Binding var isSelected: Bool
    let credentials: any CredentialStore
    /// Se llama al guardar o borrar la clave, para refrescar la disponibilidad.
    let onCredentialsChanged: () -> Void
    /// Controlador del login con GitHub (solo para la tarjeta de GitHub Models).
    let githubLoginController: GitHubLoginController?

    @AppStorage private var model: String
    @AppStorage(MentorPreferences.githubLoginKey) private var githubLogin = ""
    @State private var keyDraft = ""
    @State private var errorMessage: String?

    init(kind: MentorProviderKind, availability: MentorAvailability?, isSelected: Binding<Bool>,
         credentials: any CredentialStore, githubLoginController: GitHubLoginController? = nil,
         onCredentialsChanged: @escaping () -> Void) {
        self.kind = kind
        self.availability = availability
        self._isSelected = isSelected
        self.credentials = credentials
        self.onCredentialsChanged = onCredentialsChanged
        self.githubLoginController = githubLoginController
        self._model = AppStorage(wrappedValue: "", MentorPreferences.modelKey(for: kind))
    }

    private var hasKey: Bool { availability == .available }

    var body: some View {
        Card {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: symbol)
                    .font(.title2)
                    .frame(width: 44, height: 44)
                    .background(.quaternary, in: .rect(cornerRadius: 10))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text(kind.displayName).font(.title3.bold())
                        badge
                    }
                    Text(detail)
                        .foregroundStyle(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                    Label {
                        Text("Al pedir una revisión se envían a \(kind.vendorName) el enunciado, tu código y los resultados de los tests.")
                    } icon: {
                        Image(systemName: "network").foregroundStyle(.orange)
                    }
                    .font(.callout)
                    .fixedSize(horizontal: false, vertical: true)

                    credentialRow
                    if let errorMessage {
                        Text(errorMessage).font(.callout).foregroundStyle(.red)
                    }

                    LabeledContent("Modelo") {
                        TextField("Modelo", text: $model, prompt: Text(kind.defaultModel))
                            .labelsHidden()
                            .textFieldStyle(.roundedBorder)
                            .frame(maxWidth: 260)
                            .autocorrectionDisabled()
                    }

                    Toggle("Usar como mentor", isOn: $isSelected)
                        .toggleStyle(.switch)
                        .disabled(!hasKey && !isSelected)
                        .accessibilityIdentifier("mentorToggle.\(kind.rawValue)")
                }
            }
        }
    }

    /// En GitHub se ofrece el login con la cuenta si la GitHub App está configurada.
    private var offersGitHubLogin: Bool {
        kind == .githubModels && GitHubAppConfiguration.isLoginAvailable && githubLoginController != nil
    }

    @ViewBuilder
    private var credentialRow: some View {
        if hasKey {
            HStack {
                if kind == .githubModels, !githubLogin.isEmpty {
                    Label("Conectado como @\(githubLogin)", systemImage: "person.crop.circle.badge.checkmark")
                    Button("Cerrar sesión", role: .destructive) { save(nil) }
                    if let url = GitHubAppConfiguration.authorizationsURL {
                        Link("Revocar acceso en GitHub", destination: url)
                    }
                } else {
                    Label("Clave guardada en el Llavero", systemImage: "key.fill")
                    Button("Eliminar clave", role: .destructive) { save(nil) }
                }
            }
        } else if offersGitHubLogin, let githubLoginController {
            GitHubLoginSection(controller: githubLoginController)
            DisclosureGroup("Usar un token personal") {
                manualKeyRow
            }
        } else {
            manualKeyRow
        }
    }

    private var manualKeyRow: some View {
        HStack {
            SecureField(text: $keyDraft, prompt: Text(credentialLabel)) {
                Text(credentialLabel)
            }
                .labelsHidden()
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: 320)
                .onSubmit { save(keyDraft) }
            Button("Guardar") { save(keyDraft) }
                .disabled(keyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            if let url = kind.credentialHelpURL {
                Link(destination: url) {
                    Label {
                        Text(getCredentialTitle)
                    } icon: {
                        Image(systemName: "arrow.up.right.square")
                    }
                }
            }
        }
    }

    private func save(_ secret: String?) {
        do {
            try credentials.setSecret(secret, for: kind)
            // Un token pegado a mano o un cierre de sesión ya no corresponden al usuario mostrado.
            if kind == .githubModels { githubLogin = "" }
            keyDraft = ""
            errorMessage = nil
        } catch {
            errorMessage = String(describing: error)
        }
        onCredentialsChanged()
    }

    private var badge: some View {
        Text(hasKey
             ? LocalizedStringResource("CONFIGURADO", comment: "Uppercase badge: an API key for this AI provider is saved")
             : LocalizedStringResource("SIN CLAVE", comment: "Uppercase badge: no API key saved for this AI provider"))
            .font(.caption2.weight(.bold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .foregroundStyle(hasKey ? .primary : .secondary)
            .background((hasKey ? Color.green : Color.secondary).opacity(0.2), in: .capsule)
    }

    private var symbol: String {
        switch kind {
        case .openAI: "bubble.left.and.text.bubble.right"
        case .anthropic: "text.bubble"
        case .githubModels: "chevron.left.forwardslash.chevron.right"
        case .appleIntelligence: "apple.intelligence"
        }
    }

    private var detail: LocalizedStringResource {
        switch kind {
        case .openAI:
            LocalizedStringResource("Usa tu clave de API de OpenAI. El uso se factura en tu cuenta de la plataforma de OpenAI, que es distinta de la suscripción a ChatGPT.",
                                    comment: "Settings: description of the OpenAI mentor provider")
        case .anthropic:
            LocalizedStringResource("Usa tu clave de API de Anthropic. El uso se factura en tu cuenta de Claude Console, que es distinta de la suscripción a Claude.",
                                    comment: "Settings: description of the Anthropic (Claude) mentor provider")
        case .githubModels:
            LocalizedStringResource("Los modelos de GitHub incluidos con tu cuenta (también con Copilot). Inicia sesión con tu propia cuenta de GitHub: las revisiones usan tu cuota de GitHub Models. También puedes usar un token personal con el permiso «Models: read».",
                                    comment: "Settings: description of the GitHub Models mentor provider. 'Models: read' is the literal name of a GitHub token permission.")
        case .appleIntelligence:
            LocalizedStringResource("Se ejecuta en tu Mac.", comment: "Settings: Apple Intelligence description")
        }
    }

    private var credentialLabel: LocalizedStringResource {
        kind == .githubModels
            ? LocalizedStringResource("Token personal de GitHub", comment: "Placeholder for the GitHub personal access token field")
            : LocalizedStringResource("Clave de API", comment: "Placeholder for the API key field")
    }

    private var getCredentialTitle: LocalizedStringResource {
        kind == .githubModels
            ? LocalizedStringResource("Crear token", comment: "Link to GitHub to create a personal access token")
            : LocalizedStringResource("Obtener clave", comment: "Link to the provider's website to create an API key")
    }
}

#Preview {
    VStack(spacing: 16) {
        RemoteMentorCard(kind: .anthropic, availability: .available, isSelected: .constant(true),
                         credentials: InMemoryCredentialStore([.anthropic: "key"]), onCredentialsChanged: {})
        RemoteMentorCard(kind: .githubModels, availability: .unavailable(reason: ""), isSelected: .constant(false),
                         credentials: InMemoryCredentialStore(), onCredentialsChanged: {})
    }
    .padding()
    .frame(width: 820)
}
