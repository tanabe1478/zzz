import Foundation
import Testing
@testable import NanoCodeCore

@Test func parsesEventSplitAcrossNetworkChunks() {
    var parser = SSEParser()

    #expect(parser.feed(Data("data: {\"text\":\"hel".utf8)).isEmpty)
    let events = parser.feed(Data("lo\"}\n\n".utf8))

    #expect(events == [SSEEvent(data: #"{"text":"hello"}"#)])
}

@Test func parsesMultipleEventsAndCRLF() {
    var parser = SSEParser()
    let input = "event: message\r\nid: 42\r\ndata: first\r\ndata: second\r\n\r\ndata: [DONE]\r\n\r\n"

    let events = parser.feed(Data(input.utf8))

    #expect(events == [
        SSEEvent(event: "message", data: "first\nsecond", id: "42"),
        SSEEvent(data: "[DONE]"),
    ])
}

@Test func ignoresCommentsWithoutLosingFollowingEvents() {
    var parser = SSEParser()
    let events = parser.feed(Data(": keep-alive\n\ndata: ok\n\n".utf8))

    #expect(events == [SSEEvent(data: "ok")])
}
