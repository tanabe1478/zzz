public struct Message: Sendable, Equatable, Codable {
    public enum Role: String, Sendable, Codable {
        case system
        case user
        case assistant
        case tool
    }

    public let role: Role
    public let content: String

    public init(role: Role, content: String) {
        self.role = role
        self.content = content
    }
}

public struct GenerateRequest: Sendable, Equatable {
    public let messages: [Message]
    public let temperature: Double?
    public let maxTokens: Int?

    public init(messages: [Message], temperature: Double? = nil, maxTokens: Int? = nil) {
        self.messages = messages
        self.temperature = temperature
        self.maxTokens = maxTokens
    }
}

public protocol LanguageModel: Sendable {
    func stream(request: GenerateRequest) -> AsyncThrowingStream<StreamEvent, any Error>
}
