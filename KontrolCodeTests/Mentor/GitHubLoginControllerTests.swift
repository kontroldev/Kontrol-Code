import Foundation
import Testing
@testable import KontrolCode

/// Transporte con respuestas en orden (device code, sondeos y /user).
nonisolated private final class ReplayTransport: HTTPTransport, @unchecked Sendable {
    private var replies: [String]
    init(_ replies: [String]) { self.replies = replies }

    func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
        return (Data(replies.removeFirst().utf8), response)
    }
}

/// Almacén que acepta guardar pero nunca devuelve nada: reproduce un Llavero que no se puede leer.
nonisolated private final class WriteOnlyStore: CredentialStore {
    func secret(for kind: MentorProviderKind) -> String? { nil }
    func setSecret(_ secret: String?, for kind: MentorProviderKind) throws {}
}

@MainActor
@Suite("Controlador del inicio de sesión con GitHub")
struct GitHubLoginControllerTests {
    static let replies = [
        #"{"device_code":"DC","user_code":"ABCD-1234","verification_uri":"https://github.com/login/device","expires_in":900,"interval":1}"#,
        #"{"error":"authorization_pending"}"#,
        #"{"access_token":"ghu_test","token_type":"bearer"}"#,
        #"{"login":"alumna"}"#,
    ]

    private func makeController(store: any CredentialStore, defaults: UserDefaults) -> GitHubLoginController {
        GitHubLoginController(credentials: store, defaults: defaults) {
            var flow = GitHubDeviceFlow(clientID: "Iv23test", transport: ReplayTransport(Self.replies))
            flow.sleep = { _ in }
            return flow
        }
    }

    private func waitUntilFinished(_ controller: GitHubLoginController) async {
        for _ in 0..<200 {
            switch controller.state {
            case .idle, .failed: return
            default: await Task.yield()
            }
        }
    }

    @Test("Guarda el token, lo verifica y avisa del login completado")
    func success() async throws {
        let defaults = try #require(UserDefaults(suiteName: "GitHubLoginControllerTests.success"))
        defaults.removePersistentDomain(forName: "GitHubLoginControllerTests.success")
        let store = InMemoryCredentialStore()
        let controller = makeController(store: store, defaults: defaults)
        var codeShown = false

        controller.start { _ in codeShown = true }
        await waitUntilFinished(controller)

        #expect(controller.state == .idle)
        #expect(controller.completedLogins == 1)
        #expect(codeShown)
        #expect(store.secret(for: .githubModels) == "ghu_test")
        #expect(defaults.string(forKey: MentorPreferences.githubLoginKey) == "alumna")
    }

    @Test("Si el Llavero no devuelve el token, muestra un error en lugar de volver en silencio")
    func readBackFailure() async throws {
        let defaults = try #require(UserDefaults(suiteName: "GitHubLoginControllerTests.readBack"))
        let controller = makeController(store: WriteOnlyStore(), defaults: defaults)

        controller.start { _ in }
        await waitUntilFinished(controller)

        guard case .failed = controller.state else {
            Issue.record("Se esperaba un error visible, estado: \(controller.state)")
            return
        }
        #expect(controller.completedLogins == 0)
    }
}
