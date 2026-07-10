import XCTest
@testable import AuxWar

final class SongCatalogTests: XCTestCase {
    func testRoundsGroupByCategoryInFirstSeenOrder() {
        let songs = [
            Song(id: 1, title: "a", artist: "x", year: 2000, category: "Rock"),
            Song(id: 2, title: "b", artist: "y", year: 2001, category: "Rap"),
            Song(id: 3, title: "c", artist: "z", year: 2002, category: "Rock"),
        ]
        let rounds = SongCatalog.rounds(from: songs)
        XCTAssertEqual(rounds.count, 2)
        XCTAssertEqual(rounds[0].map(\.id), [1, 3]) // Rock first-seen
        XCTAssertEqual(rounds[1].map(\.id), [2])    // Rap second
    }
}
