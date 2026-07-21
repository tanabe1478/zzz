public enum FinishReason: String, Sendable, Equatable, Codable {
    case stop
    case length
    case toolCalls = "tool_calls"
    case contentFilter = "content_filter"
    case error
}

public struct Usage: Sendable, Equatable, Codable {
    public var promptTokens: Int?
    public var completionTokens: Int?
    public var totalTokens: Int?

    public init(promptTokens: Int? = nil, completionTokens: Int? = nil, totalTokens: Int? = nil) {
        self.promptTokens = promptTokens
        self.completionTokens = completionTokens
        self.totalTokens = totalTokens
    }
}

public struct ToolCallDelta: Sendable, Equatable {
    public let index: Int
    public let id: String?
    public let name: String?
    public let argumentsFragment: String?

    public init(index: Int, id: String? = nil, name: String? = nil, argumentsFragment: String? = nil) {
        self.index = index
        self.id = id
        self.name = name
        self.argumentsFragment = argumentsFragment
    }
}

public enum StreamEvent: Sendable, Equatable {
    case textDelta(String)
    case toolCallDelta(ToolCallDelta)
    case usage(Usage)
    case completed(FinishReason)
}
