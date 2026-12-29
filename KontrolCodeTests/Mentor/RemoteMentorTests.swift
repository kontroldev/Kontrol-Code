import Foundation
import Testing
@testable import KontrolCode

/// Transporte simulado: devuelve una respuesta fija y guarda la última petición.
nonisolated private final class StubTransport: HTTPTransport, @unchecked Sendable {
    let status: Int
    let body: Data
    private(set) var lastRequest: URLRequest?

    init(status: Int = 200, json: String) {
        self.status = status
        self.body = Data(json.utf8)
    }

    func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
        lastRequest = request
        let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
        return (body, response)
    }
}

@Suite("Mentores externos")
struct RemoteMentorTests {
    let request = MentorRequest(challengeTitle: "T", statement: "Enunciado", code: "let x = 1",
                                testSummary: ["✓ a"], allTestsPassed: true, rubric: ["r"])

    static let reviewJSON = #"{"verdict":"Bien","strengths":["a","b","c","d"],"improvement":"i","edgeCase":"e","reflectionQuestion":"q"}"#

    private func body(of urlRequest: URLRequest) throws -> [String: Any] {
        let data = try #require(urlRequest.httpBody)
        return try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
    }

    @Test("Sin clave no está disponible")
    func unavailableWithoutKey() {
        let mentor = RemoteMentor(kind: .openAI, model: "m", credentials: InMemoryCredentialStore())
        guard case .unavailable = mentor.availability() else {
            Issue.record("Debería no estar disponible")
            return
        }
    }

    @Test("Petición a Anthropic con salida estructurada y cabeceras")
    func anthropicRequest() throws {
        let urlRequest = try RemoteMentor.makeURLRequest(kind: .anthropic, model: "claude-opus-5-5",
                                                         key: "sk-test", request: request)
        #expect(urlRequest.url?.host() == "api.anthropic.com")
        #expect(urlRequest.value(forHTTPHeaderField: "x-api-key") == "sk-test")
        #expect(urlRequest.value(forHTTPHeaderField: "anthropic-version") == RemoteMentor.anthropicVersion)
        #expect(urlRequest.value(forHTTPHeaderField: "Authorization") == nil)
        let json = try body(of: urlRequest)
        #expect(json["model"] as? String == "claude-opus-5-5")
        #expect(json["system"] as? String == MentorPrompt.instructions)
        #expect(json["fallbacks"] as? String == "default")
        let format = (json["output_config"] as? [String: Any])?["format"] as? [String: Any]
        #expect(format?["type"] as? String == "json_schema")
    }

    @Test("Petición a GitHub Models con token y cabeceras de GitHub")
    func githubRequest() throws {
        let urlRequest = try RemoteMentor.makeURLRequest(kind: .githubModels, model: "openai/gpt-4.1",
                                                         key: "ghp_test", request: request)
        #expect(urlRequest.url?.host() == "models.github.ai")
        #expect(urlRequest.value(forHTTPHeaderField: "Authorization") == "Bearer ghp_test")
        #expect(urlRequest.value(forHTTPHeaderField: "X-GitHub-Api-Version") == "2022-11-28")
        let json = try body(of: urlRequest)
        let messages = try #require(json["messages"] as? [[String: Any]])
        #expect(messages.first?["role"] as? String == "system")
        #expect((messages.last?["content"] as? String)?.contains("<codigo_del_estudiante>") == true)
    }

    @Test("Revisión completa con OpenAI")
    func openAIReview() async throws {
        let escaped = Self.reviewJSON.replacingOccurrences(of: "\"", with: "\\\"")
        let transport = StubTransport(json: #"{"choices":[{"finish_reason":"stop","message":{"content":"\#(escaped)"}}]}"#)
        let mentor = RemoteMentor(kind: .openAI, model: "gpt-5",
                                  credentials: InMemoryCredentialStore([.openAI: "sk"]), transport: transport)
        let review = try await mentor.review(request)
        #expect(review.verdict == "Bien")
        #expect(review.strengths == ["a", "b", "c"])
        #expect(review.providerName == MentorProviderKind.openAI.displayName)
        #expect(transport.lastRequest?.url?.host() == "api.openai.com")
    }

    @Test("Parsea la respuesta de Anthropic y detecta rechazos")
    func anthropicParsing() throws {
        let escaped = Self.reviewJSON.replacingOccurrences(of: "\"", with: "\\\"")
        let ok = Data(#"{"stop_reason":"end_turn","content":[{"type":"thinking","thinking":""},{"type":"text","text":"\#(escaped)"}]}"#.utf8)
        #expect(try RemoteMentor.parseReview(kind: .anthropic, data: ok).verdict == "Bien")

        let refused = Data(#"{"stop_reason":"refusal","content":[]}"#.utf8)
        #expect(throws: MentorError.self) { try RemoteMentor.parseReview(kind: .anthropic, data: refused) }
    }

    @Test("Acepta JSON envuelto en un bloque de código")
    func stripsCodeFence() {
        #expect(RemoteMentor.stripCodeFence("```json\n{\"a\":1}\n```") == "{\"a\":1}")
        #expect(RemoteMentor.stripCodeFence("{\"a\":1}") == "{\"a\":1}")
    }

    @Test("Un 401 no muestra la respuesta del proveedor (podría incluir parte de la clave)")
    func unauthorizedHidesBody() {
        let error = RemoteMentor.httpError(status: 401, data: Data(#"{"error":{"message":"Incorrect API key sk-abc"}}"#.utf8),
                                           vendor: "OpenAI")
        #expect(!error.description.contains("sk-abc"))
    }

    @Test("El almacén en memoria guarda y borra claves")
    func inMemoryStore() throws {
        let store = InMemoryCredentialStore()
        try store.setSecret("  key  ", for: .anthropic)
        #expect(store.secret(for: .anthropic) == "key")
        try store.setSecret(nil, for: .anthropic)
        #expect(store.secret(for: .anthropic) == nil)
    }
}
