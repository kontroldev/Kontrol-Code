import Foundation

/// Transporte HTTP inyectable para poder probar el mentor remoto sin red.
nonisolated protocol HTTPTransport: Sendable {
    func send(_ request: URLRequest) async throws -> (Data, URLResponse)
}

nonisolated struct URLSessionTransport: HTTPTransport {
    var session: URLSession = .shared

    func send(_ request: URLRequest) async throws -> (Data, URLResponse) {
        try await session.data(for: request)
    }
}

/// Mentor que usa un proveedor externo (OpenAI, Anthropic o GitHub Models) con la clave
/// del propio alumno. Envía exactamente los mismos datos mínimos que Apple Intelligence
/// (`MentorRequest`) y solo cuando el alumno pide una revisión.
nonisolated struct RemoteMentor: MentorProvider {
    let kind: MentorProviderKind
    let model: String
    let credentials: any CredentialStore
    var transport: any HTTPTransport = URLSessionTransport()

    /// Versión de la API de Anthropic.
    static let anthropicVersion = "2026-10-21"
    /// Modelos de Anthropic que admiten el reintento automático en otro modelo si el
    /// primero rechaza la petición (`fallbacks: "default"`).
    static let anthropicFallbackModels: Set<String> = [
        "claude-opus-5-5", "claude-opus-5", "claude-sonnet-5-5", "claude-fable-5-1", "claude-fable-5-2",
    ]
    static let requestTimeout: TimeInterval = 120

    var displayName: String { kind.displayName }

    func availability() -> MentorAvailability {
        guard kind.isRemote else {
            return .unavailable(reason: String(localized: "Proveedor no válido.",
                                               comment: "Mentor unavailable: internal configuration error"))
        }
        if let key = credentials.secret(for: kind), !key.isEmpty { return .available }
        return .unavailable(reason: String(localized: "Añade tu clave de \(kind.vendorName) en Ajustes para usar este mentor.",
                                           comment: "Mentor unavailable: the API key is missing. The variable is a company name (OpenAI, Anthropic, GitHub)."))
    }

    @concurrent
    func review(_ request: MentorRequest) async throws -> MentorReview {
        guard let key = credentials.secret(for: kind), !key.isEmpty else {
            if case .unavailable(let reason) = availability() { throw MentorError.unavailable(reason) }
            throw MentorError.unavailable("")
        }
        let urlRequest = try Self.makeURLRequest(kind: kind, model: model, key: key, request: request)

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
            throw MentorError.generationFailed(String(
                localized: "No se pudo conectar con \(kind.vendorName). Comprueba tu conexión a Internet.",
                comment: "Mentor error: network failure. The variable is a company name."))
        }

        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard (200..<300).contains(status) else {
            throw Self.httpError(status: status, data: data, vendor: kind.vendorName)
        }
        let payload = try Self.parseReview(kind: kind, data: data)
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

    static func makeURLRequest(kind: MentorProviderKind, model: String, key: String,
                               request: MentorRequest) throws -> URLRequest {
        guard let api = kind.remoteAPI, let endpoint = kind.endpoint else {
            throw MentorError.unavailable(String(localized: "Proveedor no válido.",
                                                 comment: "Mentor unavailable: internal configuration error"))
        }
        var urlRequest = URLRequest(url: endpoint, cachePolicy: .reloadIgnoringLocalCacheData,
                                    timeoutInterval: requestTimeout)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body: [String: Any]
        switch api {
        case .anthropicMessages:
            urlRequest.setValue(key, forHTTPHeaderField: "x-api-key")
            urlRequest.setValue(anthropicVersion, forHTTPHeaderField: "anthropic-version")
            var anthropicBody: [String: Any] = [
                "model": model,
                "max_tokens": 16_000,
                "system": MentorPrompt.instructions,
                "messages": [["role": "user", "content": MentorPrompt.prompt(for: request)]],
                "output_config": [
                    "effort": "medium",
                    "format": ["type": "json_schema", "schema": MentorPrompt.reviewSchema],
                ] as [String: Any],
            ]
            if anthropicFallbackModels.contains(model) {
                urlRequest.setValue("server-side-fallback-2026-07-01", forHTTPHeaderField: "anthropic-beta")
                anthropicBody["fallbacks"] = "default"
            }
            body = anthropicBody

        case .chatCompletions:
            urlRequest.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
            if kind == .githubModels {
                urlRequest.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
                urlRequest.setValue("2022-11-28", forHTTPHeaderField: "X-GitHub-Api-Version")
            }
            body = [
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
        }
        urlRequest.httpBody = try JSONSerialization.data(withJSONObject: body)
        return urlRequest
    }

    // MARK: - Respuesta

    struct ReviewPayload: Decodable, Equatable {
        var verdict: String
        var strengths: [String]
        var improvement: String
        var edgeCase: String
        var reflectionQuestion: String
    }

    static func parseReview(kind: MentorProviderKind, data: Data) throws -> ReviewPayload {
        let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
        let text: String?

        switch kind.remoteAPI {
        case .anthropicMessages:
            switch json?["stop_reason"] as? String {
            case "refusal": throw refusedError(vendor: kind.vendorName)
            case "max_tokens": throw truncatedError
            default: break
            }
            let blocks = json?["content"] as? [[String: Any]] ?? []
            text = blocks.first { $0["type"] as? String == "text" }?["text"] as? String

        case .chatCompletions:
            let choice = (json?["choices"] as? [[String: Any]])?.first
            let message = choice?["message"] as? [String: Any]
            if let refusal = message?["refusal"] as? String, !refusal.isEmpty {
                throw refusedError(vendor: kind.vendorName)
            }
            if choice?["finish_reason"] as? String == "length" { throw truncatedError }
            text = message?["content"] as? String

        case nil:
            text = nil
        }

        guard let text, let payloadData = stripCodeFence(text).data(using: .utf8),
              let payload = try? JSONDecoder().decode(ReviewPayload.self, from: payloadData) else {
            throw MentorError.generationFailed(String(
                localized: "La respuesta de \(kind.vendorName) no tiene el formato esperado.",
                comment: "Mentor error: the provider returned an unexpected response. The variable is a company name."))
        }
        return payload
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

    static func httpError(status: Int, data: Data, vendor: String) -> MentorError {
        switch status {
        case 401, 403:
            return .generationFailed(String(
                localized: "\(vendor) rechazó la clave. Revísala en Ajustes (y sus permisos).",
                comment: "Mentor error: the API key is invalid or lacks permissions. The variable is a company name."))
        case 429:
            return .generationFailed(String(
                localized: "Has alcanzado el límite de uso de \(vendor). Inténtalo más tarde.",
                comment: "Mentor error: rate limit or quota reached. The variable is a company name."))
        default:
            // No se muestra el cuerpo completo: solo el mensaje de error del proveedor, si lo hay.
            let json = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
            let message = (json?["error"] as? [String: Any])?["message"] as? String
            let detail = message.map { String($0.prefix(300)) } ?? "HTTP \(status)"
            return .generationFailed("\(vendor): \(detail)")
        }
    }

    private static func refusedError(vendor: String) -> MentorError {
        .generationFailed(String(localized: "\(vendor) rechazó revisar este código.",
                                 comment: "Mentor error: the provider's safety system declined the request. The variable is a company name."))
    }

    private static var truncatedError: MentorError {
        .generationFailed(String(localized: "La respuesta se cortó antes de terminar. Inténtalo de nuevo.",
                                 comment: "Mentor error: the model response was truncated"))
    }
}
