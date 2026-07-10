import XCTest
@testable import AuxWar

final class PreviewResolverTests: XCTestCase {
    func testParsesPreviewURLFromLookupJSON() throws {
        let json = """
        {"resultCount":1,"results":[{"trackId":1421658123,"trackName":"SICKO MODE","artistName":"Travis Scott","previewUrl":"https://audio-ssl.itunes.apple.com/x.m4a"}]}
        """.data(using: .utf8)!
        let url = try PreviewResolver.parsePreviewURL(from: json)
        XCTAssertEqual(url.absoluteString, "https://audio-ssl.itunes.apple.com/x.m4a")
    }

    func testThrowsWhenNoResults() {
        let json = """
        {"resultCount":0,"results":[]}
        """.data(using: .utf8)!
        XCTAssertThrowsError(try PreviewResolver.parsePreviewURL(from: json))
    }
}
