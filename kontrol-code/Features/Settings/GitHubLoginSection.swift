import AppKit
import SwiftUI

/// "Iniciar sesión con GitHub" mediante device flow: muestra el código, abre github.com y
/// espera a que el usuario autorice. El estado vive en `GitHubLoginController` (en `AppModel`),
/// así que la vista puede aparecer y desaparecer sin cancelar el login.
struct GitHubLoginSection: View {
    let controller: GitHubLoginController

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            switch controller.state {
            case .idle, .failed:
                Button {
                    controller.start(onCodeReady: copyAndOpen)
                } label: {
                    Label("Iniciar sesión con GitHub", systemImage: "person.badge.key")
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("githubLoginButton")
                if case .failed(let message) = controller.state {
                    Text(message).font(.callout).foregroundStyle(.red)
                }

            case .requestingCode:
                HStack {
                    ProgressView().controlSize(.small)
                    Text("Pidiendo un código a GitHub…")
                }

            case .waiting(let code):
                waitingView(code)

            case .savingToken:
                HStack {
                    ProgressView().controlSize(.small)
                    Text("Guardando el acceso en el Llavero…")
                }
            }
        }
    }

    private func waitingView(_ code: GitHubDeviceFlow.DeviceCode) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Introduce este código en GitHub para autorizar a Kontrol Code:")
            Text(code.userCode)
                .font(.system(.title, design: .monospaced).bold())
                .textSelection(.enabled)
                .accessibilityLabel(Text("Código \(code.userCode)"))
            HStack {
                Button("Copiar código y abrir GitHub", systemImage: "arrow.up.right.square") {
                    copyAndOpen(code)
                }
                .buttonStyle(.borderedProminent)
                Button("Cancelar", role: .cancel) { controller.cancel() }
            }
            HStack {
                ProgressView().controlSize(.small)
                Text("Esperando la autorización…").foregroundStyle(.secondary)
            }
        }
    }

    private func copyAndOpen(_ code: GitHubDeviceFlow.DeviceCode) {
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(code.userCode, forType: .string)
        NSWorkspace.shared.open(code.verificationURL)
    }
}
