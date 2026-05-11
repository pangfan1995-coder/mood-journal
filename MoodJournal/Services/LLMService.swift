import Foundation

struct LLMService {
    private static let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!

    private struct Request: Encodable {
        let model = "claude-sonnet-4-6"
        let max_tokens = 600
        let system: String
        let messages: [Message]

        struct Message: Encodable {
            let role = "user"
            let content: String
        }
    }

    private struct Response: Decodable {
        let content: [Block]
        struct Block: Decodable {
            let text: String
        }
    }

    static func generateEntry(from rawInput: String, apiKey: String) async throws -> String {
        var urlRequest = URLRequest(url: endpoint)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        urlRequest.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")

        let system = """
        You are a personal diary writer. Transform the user's raw notes into a polished diary entry.
        - Write in first person.
        - Maintain the emotional tone of the input exactly as given.
        - Keep the output between 200 and 300 words.
        - Do not add any information, events, or feelings not clearly implied by the input.
        - Write as natural prose — no titles, headers, or bullet points.
        """

        let body = Request(system: system, messages: [.init(content: rawInput)])
        urlRequest.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: urlRequest)

        guard let http = response as? HTTPURLResponse else {
            throw LLMError.noResponse
        }
        guard http.statusCode == 200 else {
            throw LLMError.httpError(http.statusCode)
        }

        let decoded = try JSONDecoder().decode(Response.self, from: data)
        guard let text = decoded.content.first?.text, !text.isEmpty else {
            throw LLMError.emptyResponse
        }
        return text
    }

    enum LLMError: LocalizedError {
        case noResponse
        case httpError(Int)
        case emptyResponse

        var errorDescription: String? {
            switch self {
            case .noResponse:
                return "No response from server. Check your internet connection."
            case .httpError(let code) where code == 401:
                return "Invalid API key. Please update it in Settings."
            case .httpError(let code) where code == 429:
                return "API rate limit reached. Please wait a moment and try again."
            case .httpError(let code):
                return "Server error (\(code)). Please try again."
            case .emptyResponse:
                return "The AI returned an empty response. Please try again."
            }
        }
    }
}
