import Foundation
import OSLog

/// Configuración de la GitHub App de Kontrol Code.
nonisolated enum GitHubAppConfiguration {
    /// Client ID público de la GitHub App (empieza por `Iv23`). No es un secreto: la app no
    /// usa client secret ni clave privada. Si está vacío, solo se ofrece el token personal.
    static let clientID = "Iv23li5E9lxPZ5aE7s3x"

    static var isLoginAvailable: Bool { !clientID.isEmpty }

    /// Página donde el usuario puede revocar el acceso de la app en GitHub.
    static let authorizationsURL = URL(string: "https://github.com/settings/apps/authorizations")
}

nonisolated enum GitHubLoginError: Error, Equatable, CustomStringConvertible {
    case expired
    case denied
    case deviceFlowDisabled
    case network
    case unexpected(String)

    var description: String {
        switch self {
        case .expired:
            String(localized: "El código ha caducado. Vuelve a iniciar sesión.",
                   comment: "GitHub login error: the device code expired before the user authorized")
        case .denied:
            String(localized: "Has cancelado la autorización en GitHub.",
                   comment: "GitHub login error: the user denied access")
        case .deviceFlowDisabled:
            String(localized: "La app de GitHub no tiene activado el inicio de sesión por dispositivo.",
                   comment: "GitHub login error: device flow is disabled in the GitHub App settings")
        case .network:
            String(localized: "No se pudo conectar con GitHub. Comprueba tu conexión a Internet.",
                   comment: "GitHub login error: network failure")
        case .unexpected(let detail):
            String(localized: "GitHub devolvió un error: \(detail)",
                   comment: "GitHub login error. The variable is the error code returned by GitHub.")
        }
    }
}

/// Inicio de sesión con GitHub mediante *device flow* (OAuth 2.0 Device Authorization Grant).
/// No necesita servidor ni client secret: la app muestra un código, el usuario lo introduce en
/// github.com y la app recibe un token de usuario que se guarda en el Llavero.
nonisolated struct GitHubDeviceFlow: Sendable {
    let clientID: String
    var transport: any HTTPTransport = URLSessionTransport()
    /// Espera entre consultas; inyectable para los tests.
    var sleep: @Sendable (Duration) async throws -> Void = { try await Task.sleep(for: $0) }
    var now: @Sendable () -> Date = { Date() }

    static let deviceCodeURL = URL(string: "https://github.com/login/device/code")!
    static let accessTokenURL = URL(string: "https://github.com/login/oauth/access_token")!
    static let userURL = URL(string: "https://api.github.com/user")!

    struct DeviceCode: Sendable, Equatable {
        var deviceCode: String
        var userCode: String
        var verificationURL: URL
        var interval: Int
        var expiresAt: Date
    }

    /// Paso 1: pide a GitHub el código que el usuario tiene que introducir.
    func start() async throws -> DeviceCode {
        MentorDiagnostics.githubLogin.info("device_code: solicitando")
        let json = try await postForm(Self.deviceCodeURL, ["client_id": clientID])
        if let error = json["error"] as? String {
            MentorDiagnostics.githubLogin.error("device_code: error=\(error, privacy: .public)")
            throw Self.error(for: error)
        }
        guard let deviceCode = json["device_code"] as? String,
              let userCode = json["user_code"] as? String,
              let uri = (json["verification_uri"] as? String).flatMap(URL.init(string:)) else {
            throw GitHubLoginError.unexpected("device_code")
        }
        let expiresIn = json["expires_in"] as? Int ?? 900
        // No se registra el user_code ni el device_code.
        MentorDiagnostics.githubLogin.info(
            "device_code: recibido interval=\(json["interval"] as? Int ?? -1, privacy: .public) expires_in=\(expiresIn, privacy: .public)")
        return DeviceCode(deviceCode: deviceCode, userCode: userCode, verificationURL: uri,
                          interval: max(json["interval"] as? Int ?? 5, 1),
                          expiresAt: now().addingTimeInterval(TimeInterval(expiresIn)))
    }

    /// Paso 2: consulta periódicamente hasta que el usuario autoriza, cancela o caduca el código.
    func waitForToken(_ code: DeviceCode) async throws -> String {
        var interval = code.interval
        while now() < code.expiresAt {
            try await sleep(.seconds(interval))
            let json = try await postForm(Self.accessTokenURL, [
                "client_id": clientID,
                "device_code": code.deviceCode,
                "grant_type": "urn:ietf:params:oauth:grant-type:device_code",
            ])
            if let token = json["access_token"] as? String, !token.isEmpty {
                // Solo se registra que llegó y su tipo; nunca el valor.
                MentorDiagnostics.githubLogin.info(
                    "poll: token recibido token_type=\(json["token_type"] as? String ?? "?", privacy: .public) prefijo_ghu=\(token.hasPrefix("ghu_"), privacy: .public)")
                return token
            }
            let errorCode = json["error"] as? String
            MentorDiagnostics.githubLogin.debug("poll: \(errorCode ?? "sin error ni token", privacy: .public)")
            switch errorCode {
            case "authorization_pending":
                continue
            case "slow_down":
                // GitHub pide esperar más: usa el intervalo que indica o suma 5 s.
                interval = json["interval"] as? Int ?? interval + 5
            case let error?:
                throw Self.error(for: error)
            case nil:
                throw GitHubLoginError.unexpected("access_token")
            }
        }
        MentorDiagnostics.githubLogin.error("poll: código caducado")
        throw GitHubLoginError.expired
    }

    /// Nombre de usuario de la cuenta conectada, para mostrarlo en Ajustes.
    func fetchLogin(token: String) async -> String? {
        var request = URLRequest(url: Self.userURL)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        request.setValue("2022-11-28", forHTTPHeaderField: "X-GitHub-Api-Version")
        guard let (data, response) = try? await transport.send(request) else {
            MentorDiagnostics.githubLogin.error("user: fallo de red o cancelado (cancelado=\(Task.isCancelled, privacy: .public))")
            return nil
        }
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        let login = json?["login"] as? String
        MentorDiagnostics.githubLogin.info("user: http=\(status, privacy: .public) login_presente=\(login != nil, privacy: .public)")
        return login
    }

    // MARK: - Auxiliares

    private func postForm(_ url: URL, _ fields: [String: String]) async throws -> [String: Any] {
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 30)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        var components = URLComponents()
        components.queryItems = fields.sorted { $0.key < $1.key }.map { URLQueryItem(name: $0.key, value: $0.value) }
        request.httpBody = Data((components.percentEncodedQuery ?? "").utf8)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await transport.send(request)
        } catch is CancellationError {
            MentorDiagnostics.githubLogin.notice("\(url.path, privacy: .public): tarea cancelada")
            throw CancellationError()
        } catch {
            if Task.isCancelled {
                MentorDiagnostics.githubLogin.notice("\(url.path, privacy: .public): tarea cancelada")
                throw CancellationError()
            }
            MentorDiagnostics.githubLogin.error(
                "\(url.path, privacy: .public): error de red \(String(describing: type(of: error)), privacy: .public) code=\((error as? URLError)?.code.rawValue ?? 0, privacy: .public)")
            throw GitHubLoginError.network
        }
        MentorDiagnostics.githubLogin.debug(
            "\(url.path, privacy: .public): http=\((response as? HTTPURLResponse)?.statusCode ?? 0, privacy: .public)")
        guard let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] else {
            throw GitHubLoginError.unexpected("JSON")
        }
        return json
    }

    static func error(for code: String) -> GitHubLoginError {
        switch code {
        case "expired_token": .expired
        case "access_denied": .denied
        case "device_flow_disabled": .deviceFlowDisabled
        default: .unexpected(code)
        }
    }
}
