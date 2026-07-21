import Foundation
import NanoCodeCore

let environment = ProcessInfo.processInfo.environment
let arguments = Array(CommandLine.arguments.dropFirst())

func printUsage() {
    print("Usage: zzz <prompt>")
    print("Environment: OPENAI_API_KEY, OPENAI_MODEL, OPENAI_BASE_URL (optional)")
}

guard !arguments.isEmpty else {
    printUsage()
    exit(2)
}

guard let apiKey = environment["OPENAI_API_KEY"], !apiKey.isEmpty else {
    FileHandle.standardError.write(Data("OPENAI_API_KEY is not set\n".utf8))
    exit(2)
}

let modelName = environment["OPENAI_MODEL"] ?? "gpt-4.1-mini"
let endpoint = environment["OPENAI_BASE_URL"] ?? "https://api.openai.com/v1/chat/completions"
let model = OpenAIChatModel(apiKey: apiKey, model: modelName, endpoint: endpoint)
let request = GenerateRequest(messages: [
    Message(role: .system, content: "You are a concise coding assistant."),
    Message(role: .user, content: arguments.joined(separator: " ")),
])

var completed = false

do {
    for try await event in model.stream(request: request) {
        switch event {
        case .textDelta(let text):
            FileHandle.standardOutput.write(Data(text.utf8))
        case .toolCallDelta:
            // Tool execution is added in the next agent-loop milestone.
            break
        case .usage(let usage):
            if let total = usage.totalTokens {
                FileHandle.standardError.write(Data("\n[tokens: \(total)]\n".utf8))
            }
        case .completed:
            completed = true
        }
    }
    if !completed {
        FileHandle.standardOutput.write(Data("\n".utf8))
    }
} catch is CancellationError {
    FileHandle.standardError.write(Data("\nCancelled\n".utf8))
    exit(130)
} catch {
    FileHandle.standardError.write(Data("\nError: \(error)\n".utf8))
    exit(1)
}
