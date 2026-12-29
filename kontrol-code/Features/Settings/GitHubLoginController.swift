import Foundation
import Observation
import OSLog

/// Ciclo de vida de "Iniciar sesión con GitHub". Vive en `AppModel`, no en la vista: así
/// un cambio de vista (o que SwiftUI la recree) no puede cancelar un login en curso.
/// Solo se cancela si el usuario pulsa «Cancelar» o si se inicia otro login.
@MainActor
@Observable
final class GitHubLoginController {
    enum State: Equatable {
        case idle
        case requestingCode
        case waiting(GitHubDeviceFlow.DeviceCode)
        case savingToken
        case failed(String)
    }

    private(set) var state: State = .idle
    /// Aumenta con cada login completado y verificado; Ajustes lo observa para refrescar
    /// la disponibilidad del mentor.
    private(set) var completedLogins = 0

    private let credentials: any CredentialStore
    private let makeFlow: () -> GitHubDeviceFlow
    private let defaults: UserDefaults
    @ObservationIgnored private var task: Task<Void, Never>?
    @ObservationIgnored private var cancelledByUser = false

    private var log: Logger { MentorDiagnostics.githubLogin }

    init(credentials: any CredentialStore,
         defaults: UserDefaults = .standard,
         makeFlow: @escaping () -> GitHubDeviceFlow = { GitHubDeviceFlow(clientID: GitHubAppConfiguration.clientID) }) {
        self.credentials = credentials
        self.defaults = defaults
        self.makeFlow = makeFlow
    }

    /// Inicia el login. `onCodeReady` se llama al recibir el código (para copiarlo y abrir GitHub).
    func start(onCodeReady: @escaping (GitHubDeviceFlow.DeviceCode) -> Void) {
        if task != nil { log.notice("start: se reemplaza un login en curso") }
        task?.cancel()
        cancelledByUser = false
        state = .requestingCode
        log.info("start: inicio de sesión solicitado")
        let flow = makeFlow()
        task = Task { [weak self] in
            await self?.run(flow: flow, onCodeReady: onCodeReady)
        }
    }

    func cancel() {
        guard task != nil else { return }
        log.info("cancel: cancelado por el usuario")
        cancelledByUser = true
        task?.cancel()
    }

    private func run(flow: GitHubDeviceFlow, onCodeReady: (GitHubDeviceFlow.DeviceCode) -> Void) async {
        defer { task = nil }
        do {
            let code = try await flow.start()
            state = .waiting(code)
            onCodeReady(code)
            log.info("etapa: esperando autorización")

            let token = try await flow.waitForToken(code)
            state = .savingToken
            log.info("etapa: guardando token en el Llavero")
            try credentials.setSecret(token, for: .githubModels)

            // Verificación inmediata: si no se puede leer lo que se acaba de guardar, se dice.
            let readBack = credentials.secret(for: .githubModels)
            let matches = readBack == token
            log.info("etapa: verificación de lectura presente=\(readBack != nil, privacy: .public) coincide=\(matches, privacy: .public)")
            guard matches else {
                state = .failed(String(
                    localized: "GitHub autorizó el acceso, pero no se pudo leer el token del Llavero. Consulta el registro de diagnóstico.",
                    comment: "GitHub login error: the token was saved but could not be read back from the Keychain"))
                return
            }

            let login = await flow.fetchLogin(token: token)
            defaults.set(login ?? "", forKey: MentorPreferences.githubLoginKey)
            state = .idle
            completedLogins += 1
            log.info("etapa: login completado (n=\(self.completedLogins, privacy: .public))")
        } catch is CancellationError {
            if cancelledByUser {
                state = .idle
            } else {
                // Antes esto se ignoraba en silencio; ahora queda visible y registrado.
                log.error("etapa: tarea cancelada sin que el usuario la cancelara")
                state = .failed(String(localized: "El inicio de sesión se interrumpió. Inténtalo de nuevo.",
                                       comment: "GitHub login error: the login task was interrupted unexpectedly"))
            }
        } catch let error as GitHubLoginError {
            log.error("etapa: error de login \(String(describing: error), privacy: .public)")
            state = .failed(error.description)
        } catch let error as CredentialStoreError {
            log.error("etapa: error del Llavero status=\(error.status, privacy: .public)")
            state = .failed(error.description)
        } catch {
            log.error("etapa: error inesperado tipo=\(String(describing: type(of: error)), privacy: .public)")
            state = .failed(String(describing: error))
        }
    }
}
