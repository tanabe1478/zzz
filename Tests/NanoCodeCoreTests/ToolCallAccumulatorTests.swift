import Testing
@testable import NanoCodeCore

@Test func reassemblesFragmentedToolArguments() throws {
    var accumulator = ToolCallAccumulator()
    accumulator.append(ToolCallDelta(index: 0, id: "call_1", name: "read_", argumentsFragment: #"{"pa"#))
    accumulator.append(ToolCallDelta(index: 0, name: "file", argumentsFragment: #"th":"main.swift"}"#))

    let calls = try accumulator.finish()

    #expect(calls == [ToolCall(
        id: "call_1",
        name: "read_file",
        arguments: .object(["path": .string("main.swift")])
    )])
}
