import Testing
@testable import NanoCodeCore

@Test func decodesTextToolCallsUsageAndCompletion() throws {
    let decoder = OpenAIStreamDecoder()

    let text = try decoder.decode(SSEEvent(data: #"{"choices":[{"delta":{"content":"Hello"},"finish_reason":null}]}"#))
    #expect(text == [.textDelta("Hello")])

    let tool = try decoder.decode(SSEEvent(data: #"{"choices":[{"delta":{"tool_calls":[{"index":0,"id":"call_1","function":{"name":"read_file","arguments":"{\"path\":"}}]},"finish_reason":null}]}"#))
    #expect(tool == [.toolCallDelta(ToolCallDelta(
        index: 0,
        id: "call_1",
        name: "read_file",
        argumentsFragment: #"{"path":"#
    ))])

    let final = try decoder.decode(SSEEvent(data: #"{"choices":[{"delta":{},"finish_reason":"tool_calls"}],"usage":{"prompt_tokens":10,"completion_tokens":4,"total_tokens":14}}"#))
    #expect(final == [
        .completed(.toolCalls),
        .usage(Usage(promptTokens: 10, completionTokens: 4, totalTokens: 14)),
    ])
}

@Test func doneMarkerProducesNoDuplicateCompletion() throws {
    #expect(try OpenAIStreamDecoder().decode(SSEEvent(data: "[DONE]")).isEmpty)
}
