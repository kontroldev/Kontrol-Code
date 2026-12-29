import Foundation
import Testing
@testable import KontrolCode

/// Transporte que devuelve respuestas en orden y guarda las peticiones.
nonisolated private final class ScriptedTransport: HTTPTransport, @unchecked Sendable {
    private var replies: [String]
    private(set) var requests: [URLRequest] = []

    init(_ replies: [String]) { self.replies = replies }

    func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
        requests.append(request)
        let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
        return (Data(replies.removeFirst().utf8), response)
    }
}

nonisolated private final class SleepRecorder: @unchecked Sendable {
    var waits: [Duration] = []
}

@Suite("Inicio de sesión con GitHub (device flow)")
struct GitHubDeviceFlowTests {
    static let deviceCodeReply = #"{"device_code":"DC","user_code":"ABCD-1234","verification_uri":"https://github.com/login/device","expires_in":900,"interval":5}"#

    private func makeFlow(_ transport: ScriptedTransport, recorder: SleepRecorder = SleepRecorder()) -> GitHubDeviceFlow {
        var flow = GitHubDeviceFlow(clientID: "Iv23test", transport: transport)
        flow.sleep = { recorder.waits.append($0) }
        return flow
    }

    @Test("Obtiene el código, espera la autorización y respeta slow_down")
    func fullFlow() async throws {
        let transport = ScriptedTransport([
            Self.deviceCodeReply,
            #"{"error":"authorization_pending"}"#,
            #"{"error":"slow_down","interval":10}"#,
            #"{"access_token":"ghu_x","token_type":"bearer"}"#,
        ])
        let recorder = SleepRecorder()
        let flow = makeFlow(transport, recorder: recorder)

        let code = try await flow.start()
        #expect(code.userCode == "ABCD-1234")
        #expect(code.verificationURL.absoluteString == "https://github.com/login/device")

        let token = try await flow.waitForToken(code)
        #expect(token == "ghu_x")
        #expect(recorder.waits == [.seconds(5), .seconds(5), .seconds(10)])

        let body = String(decoding: try #require(transport.requests.last?.httpBody), as: UTF8.self)
        #expect(body.contains("client_id=Iv23test"))
        #expect(body.contains("grant_type=urn:ietf:params:oauth:grant-type:device_code"))
        #expect(transport.requests.allSatisfy { $0.value(forHTTPHeaderField: "Accept") == "application/json" })
    }

    @Test("Traduce los errores de GitHub", arguments: [
        ("access_denied", GitHubLoginError.denied),
        ("expired_token", .expired),
        ("device_flow_disabled", .deviceFlowDisabled),
        ("otro", .unexpected("otro")),
    ])
    func errors(code: String, expected: GitHubLoginError) {
        #expect(GitHubDeviceFlow.error(for: code) == expected)
    }

    @Test("Si el usuario rechaza, termina con error")
    func denied() async throws {
        let flow = makeFlow(ScriptedTransport([Self.deviceCodeReply, #"{"error":"access_denied"}"#]))
        let code = try await flow.start()
        await #expect(throws: GitHubLoginError.denied) { try await flow.waitForToken(code) }
    }
}
