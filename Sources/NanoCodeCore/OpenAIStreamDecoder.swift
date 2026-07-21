import Foundation

public enum OpenAIStreamDecoderError: Error, Equatable {
    case invalidJSON
}

/// Converts OpenAI Chat Completions SSE payloads into provider-neutral events.
public struct OpenAIStreamDecoder: Sendable {
    public init() {}

    public func decode(_ event: SSEEvent) throws -> [StreamEvent] {
        if event.data == "[DONE]" {
            return []
        }

        guard let data = event.data.data(using: .utf8) else {
            throw OpenAIStreamDecoderError.invalidJSON
        }

        let chunk: Chunk
        do {
            chunk = try JSONDecoder().decode(Chunk.self, from: data)
        } catch {
            throw OpenAIStreamDecoderError.invalidJSON
        }

        var result: [StreamEvent] = []
        for choice in chunk.choices {
            if let content = choice.delta.content, !content.isEmpty {
                result.append(.textDelta(content))
            }
            for call in choice.delta.toolCalls ?? [] {
                result.append(.toolCallDelta(ToolCallDelta(
                    index: call.index,
                    id: call.id,
                    name: call.function?.name,
                    argumentsFragment: call.function?.arguments
                )))
            }
            if let reason = choice.finishReason {
                result.append(.completed(mapFinishReason(reason)))
            }
        }

        if let usage = chunk.usage {
            result.append(.usage(Usage(
                promptTokens: usage.promptTokens,
                completionTokens: usage.completionTokens,
                totalTokens: usage.totalTokens
            )))
        }
        return result
    }

    private func mapFinishReason(_ value: String) -> FinishReason {
        FinishReason(rawValue: value) ?? .error
    }
}

private struct Chunk: Decodable {
    let choices: [Choice]
    let usage: ChunkUsage?

    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        choices = try container.decodeIfPresent([Choice].self, forKey: .choices) ?? []
        usage = try container.decodeIfPresent(ChunkUsage.self, forKey: .usage)
    }

    enum CodingKeys: String, CodingKey {
        case choices
        case usage
    }
}

private struct Choice: Decodable {
    let delta: Delta
    let finishReason: String?

    enum CodingKeys: String, CodingKey {
        case delta
        case finishReason = "finish_reason"
    }
}

private struct Delta: Decodable {
    let content: String?
    let toolCalls: [ChunkToolCall]?

    enum CodingKeys: String, CodingKey {
        case content
        case toolCalls = "tool_calls"
    }
}

private struct ChunkToolCall: Decodable {
    let index: Int
    let id: String?
    let function: ChunkFunction?
}

private struct ChunkFunction: Decodable {
    let name: String?
    let arguments: String?
}

private struct ChunkUsage: Decodable {
    let promptTokens: Int?
    let completionTokens: Int?
    let totalTokens: Int?

    enum CodingKeys: String, CodingKey {
        case promptTokens = "prompt_tokens"
        case completionTokens = "completion_tokens"
        case totalTokens = "total_tokens"
    }
}
