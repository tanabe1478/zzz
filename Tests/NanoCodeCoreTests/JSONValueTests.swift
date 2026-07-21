import Foundation
import Testing
@testable import NanoCodeCore

@Test func JSONValueRoundTripsDynamicObjects() throws {
    let source = Data(#"{"name":"read_file","safe":true,"count":2,"paths":["a","b"],"value":null}"#.utf8)
    let decoded = try JSONDecoder().decode(JSONValue.self, from: source)
    let encoded = try JSONEncoder().encode(decoded)
    let roundTrip = try JSONDecoder().decode(JSONValue.self, from: encoded)

    #expect(roundTrip == decoded)
}
