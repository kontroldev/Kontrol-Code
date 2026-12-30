import Foundation
import OSLog

/// Transporte HTTP inyectable para poder probar el mentor local sin servidor.
nonisolated protocol HTTPTransport: Sendable {
    func send(_ request: URLRequest) async throws -> (Data, URLResponse)
}

nonisolated struct URLSessionTransport: HTTPTransport {
    var session: URLSession = .shared

    func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
        try await session.data(for: request)
    }
}

/// Mentor que usa un modelo del Mac del alumno a través de un servidor local con API compatible
/// con OpenAI (`/chat/completions`), como LM Studio u Ollama. No necesita cuenta ni clave.
/// Envía exactamente los mismos datos mínimos que Apple Intelligence (`MentorRequest`)
/// y solo cuando el alumno pide una revisión.
nonisolated struct LocalModelMentor: MentorProvider {
    let model: String
    /// URL base de la API (sin `/chat/completions`), p. ej. `http://localhost:1234/v1`.
    let baseURL: String
    var transport: any HTTPTransport = URLSessionTransport()

    /// Un modelo local puede tardar bastante, sobre todo la primera vez que se carga en memoria.
    static let requestTimeout: TimeInterval = 300
    /// Nombre usado en los mensajes de error.
    static let serverName = "LM Studio/Ollama"

    var displayName: String { MentorProviderKind.localModel.displayName }

    private var endpoint: URL? { Self.endpoint(baseURL: baseURL, path: "chat/completions") }

    func availability() -> MentorAvailability {
        guard endpoint != nil else { return .unavailable(reason: Self.invalidURLMessage) }
        if model.isEmpty {
            return .unavailable(reason: String(localized: "Elige en Ajustes el modelo que tienes cargado en LM Studio u Ollama.",
                                               comment: "Mentor unavailable: no local model chosen. LM Studio and Ollama are app names."))
        }
        return .available
    }

    @concurrent
    func review(_ request: MentorRequest) async throws -> MentorReview {
        if case .unavailable(let reason) = availability() { throw MentorError.unavailable(reason) }
        guard let endpoint else { throw MentorError.unavailable(Self.invalidURLMessage) }
        let urlRequest = try Self.makeURLRequest(endpoint: endpoint, model: model, request: request)

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await transport.send(urlRequest)
        } catch is CancellationError {
            throw CancellationError()
        } catch let error as URLError where error.code == .cancelled {
            throw CancellationError()
        } catch {
            if Task.isCancelled { throw CancellationError() }
            MentorDiagnostics.mentor.error("Fallo de red con el servidor local: \(String(describing: error), privacy: .public)")
            throw Self.connectionError(endpoint: endpoint)
        }

        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            throw Self.httpError(status: status, data: data)
        }
        let payload = try Self.parseReview(data)
        return MentorReview(
            verdict: payload.verdict,
            strengths: Array(payload.strengths.prefix(3)),
            improvement: payload.improvement,
            edgeCase: payload.edgeCase,
            reflectionQuestion: payload.reflectionQuestion,
            providerName: displayName
        )
    }

    // MARK: - Petición

    /// Une la URL base con una ruta de la API. Solo admite `http` y `https` con servidor.
    static func endpoint(baseURL: String, path: String) -> URL? {
        var base = baseURL.trimmingCharacters(in: .whitespacesAndNewlines)
        while base.hasSuffix("/") { base.removeLast() }
        guard !base.isEmpty,
              let url = URL(string: "\(base)/\(path)"),
              let scheme = url.scheme?.lowercased(), scheme == "http" || scheme == "https",
              url.host() != nil else { return nil }
        return url
    }

    static func makeURLRequest(endpoint: URL, model: String, request: MentorRequest) throws -> URLRequest {
        var urlRequest = URLRequest(url: endpoint, cachePolicy: .reloadIgnoringLocalCacheData,
                                    timeoutInterval: requestTimeout)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body: [String: Any] = [
            "model": model,
            "messages": [
                ["role": "system", "content": MentorPrompt.instructions],
                ["role": "user", "content": MentorPrompt.prompt(for: request)],
            ],
            "response_format": [
                "type": "json_schema",
                "json_schema": [
                    "name": "mentor_review",
                    "strict": true,
                    "schema": MentorPrompt.reviewSchema,
                ] as [String: Any],
            ] as [String: Any],
        ]
        urlRequest.httpBody = try JSONSerialization.data(withJSONObject: body)
        return urlRequest
    }

    // MARK: - Modelos disponibles

    /// Pide al servidor local la lista de modelos disponibles (`GET /models`).
    static func fetchModels(baseURL: String, transport: any HTTPTransport = URLSessionTransport()) async throws -> [String] {
        guard let url = endpoint(baseURL: baseURL, path: "models") else {
            throw MentorError.unavailable(invalidURLMessage)
        }
        var request = URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10)
        request.httpMethod = "GET"
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await transport.send(request)
        } catch {
            throw connectionError(endpoint: url)
        }
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else { throw httpError(status: status, data: data) }
        return parseModelList(data)
    }

    /// Lista de modelos en formato OpenAI: `{"data": [{"id": "..."}]}`.
    static func parseModelList(_ data: Data) -> [String] {
        let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        let items = json?["data"] as? [[String: Any]] ?? []
        // Los modelos de embeddings no sirven para conversar.
        return items.compactMap { $0["id"] as? String }
            .filter { !$0.localizedCaseInsensitiveContains("embed") }
            .sorted()
    }

    // MARK: - Respuesta

    struct ReviewPayload: Decodable, Equatable {
        var verdict: String
        var strengths: [String]
        var improvement: String
        var edgeCase: String
        var reflectionQuestion: String
    }
}

/// Decodificación tolerante: los modelos locales pequeños no siempre respetan el esquema estricto
/// y pueden usar `snake_case`, omitir campos o devolver `strengths` como un único texto.
/// Solo `verdict` es imprescindible.
nonisolated extension LocalModelMentor.ReviewPayload {
    private struct AnyKey: CodingKey {
        var stringValue: String
        var intValue: Int? { nil }
        init(_ string: String) { stringValue = string }
        init?(stringValue: String) { self.stringValue = stringValue }
        init?(intValue: Int) { nil }
    }

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: AnyKey.self)

        func string(_ keys: String...) -> String? {
            for key in keys {
                if let value = try? container.decodeIfPresent(String.self, forKey: AnyKey(key)) { return value }
            }
            return nil
        }

        guard let verdict = string("verdict") else {
            throw DecodingError.keyNotFound(AnyKey("verdict"), .init(codingPath: decoder.codingPath,
                                                                    debugDescription: "Falta verdict"))
        }
        self.verdict = verdict
        if let list = try? container.decodeIfPresent([String].self, forKey: AnyKey("strengths")) {
            strengths = list
        } else if let single = string("strengths") {
            strengths = [single]
        } else {
            strengths = []
        }
        improvement = string("improvement") ?? ""
        edgeCase = string("edgeCase", "edge_case") ?? ""
        reflectionQuestion = string("reflectionQuestion", "reflection_question") ?? ""
    }
}

nonisolated extension LocalModelMentor {

    static func parseReview(_ data: Data) throws -> ReviewPayload {
        let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        let choice = (json?["choices"] as? [[String: Any]])?.first
        let message = choice?["message"] as? [String: Any]
        if let refusal = message?["refusal"] as? String, !refusal.isEmpty {
            throw MentorError.generationFailed(String(
                localized: "El modelo local se negó a revisar este código. Prueba con otro modelo.",
                comment: "Mentor error: the local model refused the request"))
        }
        if choice?["finish_reason"] as? String == "length" {
            throw MentorError.generationFailed(String(
                localized: "La respuesta se cortó antes de terminar. Inténtalo de nuevo.",
                comment: "Mentor error: the model response was truncated"))
        }

        guard let text = messageText(message?["content"]) else {
            MentorDiagnostics.mentor.error(
                "Respuesta sin texto del servidor local. JSON válido: \(json != nil, privacy: .public). Claves: \(json?.keys.sorted().joined(separator: ",") ?? "-", privacy: .public). Bytes: \(data.count, privacy: .public)")
            throw unexpectedFormatError
        }
        let candidate = extractJSONObject(from: text)
        do {
            return try JSONDecoder().decode(ReviewPayload.self, from: Data(candidate.utf8))
        } catch {
            // Solo se registra el tipo de fallo y la longitud, nunca el contenido generado.
            MentorDiagnostics.mentor.error(
                "No se pudo decodificar la revisión (\(text.count, privacy: .public) caracteres): \(String(describing: error), privacy: .public)")
            throw unexpectedFormatError
        }
    }

    /// El `content` de Chat Completions suele ser un texto, pero algunos servidores
    /// lo devuelven como lista de partes (`[{"type": "text", "text": "..."}]`).
    static func messageText(_ content: Any?) -> String? {
        if let string = content as? String { return string }
        guard let parts = content as? [[String: Any]] else { return nil }
        let texts = parts.compactMap { $0["text"] as? String }
        return texts.isEmpty ? nil : texts.joined()
    }

    /// Quita el razonamiento visible (`<think>…</think>`, habitual en modelos locales), los bloques
    /// de código y cualquier texto alrededor del objeto JSON.
    static func extractJSONObject(from text: String) -> String {
        var cleaned = text
        if let thinkEnd = cleaned.range(of: "</think>", options: .backwards) {
            cleaned = String(cleaned[thinkEnd.upperBound...])
        }
        let stripped = stripCodeFence(cleaned)
        guard !stripped.hasPrefix("{"),
              let start = stripped.firstIndex(of: "{"),
              let end = stripped.lastIndex(of: "}"),
              start < end else { return stripped }
        return String(stripped[start...end])
    }

    /// Algunos modelos envuelven el JSON en un bloque de código aunque se pida salida estructurada.
    static func stripCodeFence(_ text: String) -> String {
        var trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.hasPrefix("```") else { return trimmed }
        if let firstNewline = trimmed.firstIndex(of: "\n") {
            trimmed = String(trimmed[trimmed.index(after: firstNewline)...])
        }
        if trimmed.hasSuffix("```") { trimmed.removeLast(3) }
        return trimmed.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Error HTTP del servidor local. Solo se muestra su mensaje de error, nunca el cuerpo completo.
    /// Ollama usa `{"error": {"message": …}}`; LM Studio a veces `{"error": "…"}`.
    static func httpError(status: Int, data: Data) -> MentorError {
        let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        let message = (json?["error"] as? [String: Any])?["message"] as? String ?? json?["error"] as? String
        let detail = message.map { String($0.prefix(300)) } ?? "HTTP \(status)"
        return .generationFailed("\(serverName): \(detail)")
    }

    private static func connectionError(endpoint: URL) -> MentorError {
        let server = endpoint.host().map { host in endpoint.port.map { "\(host):\($0)" } ?? host } ?? endpoint.absoluteString
        return .generationFailed(String(
            localized: "No se pudo conectar con el servidor local (\(server)). Comprueba que LM Studio u Ollama está abierto y con el servidor iniciado.",
            comment: "Mentor error: the local AI server is not reachable. The variable is host:port. LM Studio and Ollama are app names."))
    }

    private static var invalidURLMessage: String {
        String(localized: "La dirección del servidor local no es válida. Usa, por ejemplo, http://localhost:1234/v1.",
               comment: "Mentor unavailable: the local server URL typed in Settings is invalid. Keep the example URL as is.")
    }

    private static var unexpectedFormatError: MentorError {
        .generationFailed(String(
            localized: "La respuesta del modelo local no tiene el formato esperado. Prueba con un modelo más grande.",
            comment: "Mentor error: the local model returned an unexpected response"))
    }
}
