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

/// Transporte que simula un servidor apagado.
nonisolated private struct OfflineTransport: HTTPTransport {
    func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
        throw URLError(.cannotConnectToHost)
    }
}

@Suite("Mentor con modelo local")
struct LocalModelMentorTests {
    let request = MentorRequest(challengeTitle: "T", statement: "Enunciado", code: "let x = 1",
                                testSummary: ["✓ a"], allTestsPassed: true, rubric: ["r"])
    let baseURL = "http://localhost:1234/v1"

    // `nonisolated`: se usa en los argumentos de @Test, que se evalúan fuera del actor principal.
    nonisolated static let reviewJSON = #"{"verdict":"Bien","strengths":["a","b","c","d"],"improvement":"i","edgeCase":"e","reflectionQuestion":"q"}"#

    static func chatResponse(content: String) -> String {
        let escaped = content.replacingOccurrences(of: "\"", with: "\\\"").replacingOccurrences(of: "\n", with: "\\n")
        return #"{"choices":[{"finish_reason":"stop","message":{"content":"\#(escaped)"}}]}"#
    }

    @Test("Está disponible con un modelo y una URL válida; no necesita clave")
    func availability() {
        #expect(LocalModelMentor(model: "qwen", baseURL: baseURL).availability() == .available)
        #expect(LocalModelMentor(model: "", baseURL: baseURL).availability() != .available)
        #expect(LocalModelMentor(model: "qwen", baseURL: "localhost:1234").availability() != .available)
    }

    @Test("Une la URL base con la ruta de la API", arguments: [
        ("http://localhost:1234/v1", "http://localhost:1234/v1/chat/completions"),
        ("http://localhost:11434/v1/", "http://localhost:11434/v1/chat/completions"),
        ("  http://mac-estudio.local:1234/v1 ", "http://mac-estudio.local:1234/v1/chat/completions"),
    ])
    func endpointJoining(base: String, expected: String) {
        #expect(LocalModelMentor.endpoint(baseURL: base, path: "chat/completions")?.absoluteString == expected)
    }

    @Test("Rechaza URLs base sin esquema http(s) o sin servidor", arguments: ["", "localhost:1234", "ftp://host/v1", "http://"])
    func invalidEndpoint(base: String) {
        #expect(LocalModelMentor.endpoint(baseURL: base, path: "chat/completions") == nil)
    }

    @Test("La petición pide salida estructurada y no envía autorización")
    func requestShape() throws {
        let endpoint = try #require(LocalModelMentor.endpoint(baseURL: baseURL, path: "chat/completions"))
        let urlRequest = try LocalModelMentor.makeURLRequest(endpoint: endpoint, model: "qwen", request: request)
        #expect(urlRequest.httpMethod == "POST")
        #expect(urlRequest.value(forHTTPHeaderField: "Authorization") == nil)
        #expect(urlRequest.timeoutInterval == LocalModelMentor.requestTimeout)
        let data = try #require(urlRequest.httpBody)
        let json = try #require(try JSONSerialization.jsonObject(with: data) as? [String: Any])
        #expect(json["model"] as? String == "qwen")
        let messages = try #require(json["messages"] as? [[String: Any]])
        #expect(messages.first?["role"] as? String == "system")
        #expect((messages.last?["content"] as? String)?.contains("<codigo_del_estudiante>") == true)
        #expect((json["response_format"] as? [String: Any])?["type"] as? String == "json_schema")
    }

    @Test("Revisión completa con un servidor local")
    func review() async throws {
        let transport = StubTransport(json: Self.chatResponse(content: Self.reviewJSON))
        let mentor = LocalModelMentor(model: "qwen", baseURL: baseURL, transport: transport)
        let review = try await mentor.review(request)
        #expect(review.verdict == "Bien")
        #expect(review.strengths == ["a", "b", "c"])
        #expect(review.providerName == MentorProviderKind.localModel.displayName)
        #expect(transport.lastRequest?.url?.absoluteString == "http://localhost:1234/v1/chat/completions")
    }

    @Test("Sin servidor, el error explica que hay que abrir LM Studio u Ollama")
    func offlineServer() async {
        let mentor = LocalModelMentor(model: "qwen", baseURL: baseURL, transport: OfflineTransport())
        do {
            _ = try await mentor.review(request)
            Issue.record("Debería fallar")
        } catch {
            #expect(String(describing: error).contains("localhost:1234"))
        }
    }

    @Test("Una respuesta que no es JSON (p. ej. «OK» en texto plano) se rechaza")
    func plainTextResponse() {
        #expect(throws: MentorError.self) { try LocalModelMentor.parseReview(Data("OK".utf8)) }
    }

    @Test("Acepta texto alrededor del JSON, bloques de código y razonamiento <think>", arguments: [
        "Aquí tienes:\n\(reviewJSON)\nSuerte.",
        "```json\n\(reviewJSON)\n```",
        "<think>Voy a pensar {no es JSON}</think>\n\(reviewJSON)",
    ])
    func tolerantExtraction(content: String) throws {
        let data = Data(Self.chatResponse(content: content).utf8)
        #expect(try LocalModelMentor.parseReview(data).verdict == "Bien")
    }

    @Test("Acepta el contenido como lista de partes")
    func contentParts() throws {
        let escaped = Self.reviewJSON.replacingOccurrences(of: "\"", with: "\\\"")
        let data = Data(#"{"choices":[{"finish_reason":"stop","message":{"content":[{"type":"text","text":"\#(escaped)"}]}}]}"#.utf8)
        #expect(try LocalModelMentor.parseReview(data).verdict == "Bien")
    }

    @Test("Acepta snake_case y strengths como texto único")
    func lenientPayload() throws {
        let json = #"{"verdict":"Ok","strengths":"uno","improvement":"i","edge_case":"e","reflection_question":"q"}"#
        let payload = try JSONDecoder().decode(LocalModelMentor.ReviewPayload.self, from: Data(json.utf8))
        #expect(payload.strengths == ["uno"])
        #expect(payload.edgeCase == "e")
        #expect(payload.reflectionQuestion == "q")
    }

    @Test("Una respuesta cortada por longitud se avisa")
    func truncated() {
        let data = Data(#"{"choices":[{"finish_reason":"length","message":{"content":"{\"verd"}}]}"#.utf8)
        #expect(throws: MentorError.self) { try LocalModelMentor.parseReview(data) }
    }

    @Test("Lee la lista de modelos y descarta los de embeddings")
    func modelList() async throws {
        let transport = StubTransport(json: #"{"data":[{"id":"qwen2.5-coder-7b"},{"id":"text-embedding-nomic"},{"id":"llama-3.2-3b"}]}"#)
        let models = try await LocalModelMentor.fetchModels(baseURL: baseURL, transport: transport)
        #expect(models == ["llama-3.2-3b", "qwen2.5-coder-7b"])
        #expect(transport.lastRequest?.url?.absoluteString == "http://localhost:1234/v1/models")
    }

    @Test("Muestra el mensaje de error del servidor en sus dos formatos", arguments: [
        #"{"error":"Model not found"}"#,
        #"{"error":{"message":"Model not found","type":"api_error"}}"#,
    ])
    func serverErrorMessage(body: String) {
        let error = LocalModelMentor.httpError(status: 404, data: Data(body.utf8))
        #expect(error.description.contains("Model not found"))
    }

    @Test("Si el mentor activo era un proveedor retirado, se desactiva y se limpia", arguments: ["openAI", "anthropic", "githubModels"])
    func legacyProviderCleanup(rawValue: String) throws {
        let suiteName = "LocalModelMentorTests.\(rawValue).\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        defaults.set(rawValue, forKey: MentorPreferences.providerKey)
        defaults.set(true, forKey: MentorPreferences.enabledKey)
        defaults.set("modelo", forKey: "mentor.\(rawValue).model")
        defaults.set("usuario", forKey: "mentor.githubModels.login")

        MentorPreferences.removeLegacyProviders(in: defaults)

        #expect(MentorPreferences.selectedProvider(in: defaults) == .appleIntelligence)
        #expect(defaults.bool(forKey: MentorPreferences.enabledKey) == false)
        #expect(defaults.string(forKey: "mentor.\(rawValue).model") == nil)
        #expect(defaults.string(forKey: "mentor.githubModels.login") == nil)
    }

    @Test("La limpieza no toca el mentor local")
    func legacyCleanupKeepsCurrentProvider() throws {
        let suiteName = "LocalModelMentorTests.current.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        defaults.set(MentorProviderKind.localModel.rawValue, forKey: MentorPreferences.providerKey)
        defaults.set(true, forKey: MentorPreferences.enabledKey)
        defaults.set("qwen", forKey: MentorPreferences.localModelKey)

        MentorPreferences.removeLegacyProviders(in: defaults)

        #expect(MentorPreferences.selectedProvider(in: defaults) == .localModel)
        #expect(defaults.bool(forKey: MentorPreferences.enabledKey))
        #expect(MentorPreferences.localModel(in: defaults) == "qwen")
    }

    @Test("Sin servidor configurado se usa LM Studio en localhost")
    func defaultBaseURL() throws {
        let suiteName = "LocalModelMentorTests.url.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        #expect(MentorPreferences.localBaseURL(in: defaults) == "http://localhost:1234/v1")
        defaults.set(" http://localhost:11434/v1 ", forKey: MentorPreferences.localBaseURLKey)
        #expect(MentorPreferences.localBaseURL(in: defaults) == "http://localhost:11434/v1")
    }
}
