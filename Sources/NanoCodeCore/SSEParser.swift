import Foundation

public struct SSEEvent: Sendable, Equatable {
    public let event: String?
    public let data: String
    public let id: String?

    public init(event: String? = nil, data: String, id: String? = nil) {
        self.event = event
        self.data = data
        self.id = id
    }
}

/// Incrementally parses Server-Sent Events across arbitrary network chunks.
public struct SSEParser: Sendable {
    private var buffer: [UInt8] = []

    public init() {}

    public mutating func feed(_ data: Data) -> [SSEEvent] {
        feed(Array(data))
    }

    public mutating func feed(_ bytes: [UInt8]) -> [SSEEvent] {
        buffer.append(contentsOf: bytes)
        var events: [SSEEvent] = []

        while let boundary = eventBoundary(in: buffer) {
            let eventBytes = Array(buffer[..<boundary.start])
            buffer.removeFirst(boundary.end)

            if let event = parseEvent(eventBytes) {
                events.append(event)
            }
        }

        return events
    }

    private func eventBoundary(in bytes: [UInt8]) -> (start: Int, end: Int)? {
        let delimiters: [[UInt8]] = [
            [13, 10, 13, 10], // CRLF CRLF
            [10, 10],         // LF LF
            [13, 13],         // CR CR
        ]
        var best: (start: Int, end: Int)?

        for delimiter in delimiters where bytes.count >= delimiter.count {
            for start in 0...(bytes.count - delimiter.count) {
                if bytes[start..<(start + delimiter.count)].elementsEqual(delimiter) {
                    let candidate = (start: start, end: start + delimiter.count)
                    if best == nil || candidate.start < best!.start {
                        best = candidate
                    }
                    break
                }
            }
        }

        return best
    }

    private func parseEvent(_ bytes: [UInt8]) -> SSEEvent? {
        let raw = String(decoding: bytes, as: UTF8.self)
        let normalized = raw
            .replacingOccurrences(of: "\r\n", with: "\n")
            .replacingOccurrences(of: "\r", with: "\n")

        var eventName: String?
        var eventID: String?
        var dataLines: [String] = []

        for line in normalized.split(separator: "\n", omittingEmptySubsequences: false) {
            if line.hasPrefix(":") {
                continue
            }

            let parts = line.split(separator: ":", maxSplits: 1, omittingEmptySubsequences: false)
            let field = String(parts[0])
            var value = parts.count == 2 ? String(parts[1]) : ""
            if value.hasPrefix(" ") {
                value.removeFirst()
            }

            switch field {
            case "event": eventName = value
            case "data": dataLines.append(value)
            case "id": eventID = value
            default: continue
            }
        }

        guard !dataLines.isEmpty || eventName != nil else {
            return nil
        }
        return SSEEvent(event: eventName, data: dataLines.joined(separator: "\n"), id: eventID)
    }
}
