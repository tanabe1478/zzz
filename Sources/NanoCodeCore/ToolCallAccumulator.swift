import Foundation

public struct ToolCall: Sendable, Equatable {
    public let id: String
    public let name: String
    public let arguments: JSONValue

    public init(id: String, name: String, arguments: JSONValue) {
        self.id = id
        self.name = name
        self.arguments = arguments
    }
}

public enum ToolCallAccumulatorError: Error, Equatable {
    case missingID(index: Int)
    case missingName(index: Int)
    case invalidArguments(index: Int)
}

/// Reassembles tool calls whose names and JSON arguments arrive as stream fragments.
public struct ToolCallAccumulator: Sendable {
    private struct Pending: Sendable {
        var id = ""
        var name = ""
        var arguments = ""
    }

    private var pending: [Int: Pending] = [:]

    public init() {}

    public mutating func append(_ delta: ToolCallDelta) {
        var call = pending[delta.index, default: Pending()]
        if let id = delta.id { call.id += id }
        if let name = delta.name { call.name += name }
        if let fragment = delta.argumentsFragment { call.arguments += fragment }
        pending[delta.index] = call
    }

    public func finish() throws -> [ToolCall] {
        try pending.keys.sorted().map { index in
            let call = pending[index]!
            guard !call.id.isEmpty else {
                throw ToolCallAccumulatorError.missingID(index: index)
            }
            guard !call.name.isEmpty else {
                throw ToolCallAccumulatorError.missingName(index: index)
            }
            guard let data = call.arguments.data(using: .utf8),
                  let arguments = try? JSONDecoder().decode(JSONValue.self, from: data) else {
                throw ToolCallAccumulatorError.invalidArguments(index: index)
            }
            return ToolCall(id: call.id, name: call.name, arguments: arguments)
        }
    }
}
