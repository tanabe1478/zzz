import AsyncHTTPClient
import Foundation
import NIOCore

public enum OpenAIChatModelError: Error, Equatable, CustomStringConvertible {
    case invalidResponse(status: Int)

    public var description: String {
        switch self {
        case .invalidResponse(let status):
            return "OpenAI-compatible API returned HTTP \(status)"
        }
    }
}

/// OpenAI-compatible Chat Completions provider backed by AsyncHTTPClient.
/// AsyncHTTPClient is used instead of URLSession so response-body streaming is
/// consistent across the Dev Container, native Windows, and macOS.
public struct OpenAIChatModel: LanguageModel {
    private let apiKey: String
    private let model: String
    private let endpoint: String

    public init(
        apiKey: String,
        model: String,
        endpoint: String = "https://api.openai.com/v1/chat/completions"
    ) {
        self.apiKey = apiKey
        self.model = model
        self.endpoint = endpoint
    }

    public func stream(request generateRequest: GenerateRequest) -> AsyncThrowingStream<StreamEvent, any Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    var request = HTTPClientRequest(url: endpoint)
                    request.method = .POST
                    request.headers.add(name: "Authorization", value: "Bearer \(apiKey)")
                    request.headers.add(name: "Content-Type", value: "application/json")
                    request.body = .bytes(ByteBuffer(bytes: try encode(generateRequest)))

                    let response = try await HTTPClient.shared.execute(
                        request,
                        timeout: .seconds(120)
                    )
                    guard response.status == .ok else {
                        throw OpenAIChatModelError.invalidResponse(
                            status: Int(response.status.code)
                        )
                    }

                    var sseParser = SSEParser()
                    let decoder = OpenAIStreamDecoder()

                    for try await var buffer in response.body {
                        try Task.checkCancellation()
                        let bytes = buffer.readBytes(length: buffer.readableBytes) ?? []

                        for sseEvent in sseParser.feed(bytes) {
                            if sseEvent.data == "[DONE]" {
                                continuation.finish()
                                return
                            }
                            for event in try decoder.decode(sseEvent) {
                                continuation.yield(event)
                            }
                        }
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }

            continuation.onTermination = { @Sendable _ in
                task.cancel()
            }
        }
    }

    private func encode(_ request: GenerateRequest) throws -> [UInt8] {
        let body = RequestBody(
            model: model,
            messages: request.messages,
            stream: true,
            streamOptions: .init(includeUsage: true),
            temperature: request.temperature,
            maxCompletionTokens: request.maxTokens
        )
        return Array(try JSONEncoder().encode(body))
    }
}

private struct RequestBody: Encodable {
    let model: String
    let messages: [Message]
    let stream: Bool
    let streamOptions: StreamOptions
    let temperature: Double?
    let maxCompletionTokens: Int?

    enum CodingKeys: String, CodingKey {
        case model
        case messages
        case stream
        case streamOptions = "stream_options"
        case temperature
        case maxCompletionTokens = "max_completion_tokens"
    }
}

private struct StreamOptions: Encodable {
    let includeUsage: Bool

    enum CodingKeys: String, CodingKey {
        case includeUsage = "include_usage"
    }
}
