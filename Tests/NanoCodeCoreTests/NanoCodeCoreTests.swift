import Testing
@testable import NanoCodeCore

@Test func reportsVersion() {
    #expect(NanoCodeCore.version == "0.1.0")
}
