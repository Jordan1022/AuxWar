import XCTest
@testable import AuxWar

final class GameEngineTests: XCTestCase {
    func makeEngine() -> GameEngine {
        let rounds = [
            [Song(id: 1, title: "a", artist: "x", year: 2000, category: "R1"),
             Song(id: 2, title: "b", artist: "y", year: 2001, category: "R1")],
            [Song(id: 3, title: "c", artist: "z", year: 2002, category: "R2")], // final round
        ]
        return GameEngine(players: [Player(id: 0, name: "Dad", score: 0),
                                    Player(id: 1, name: "Max", score: 0)],
                          rounds: rounds)
    }

    func testStartEntersPlayingOnFirstSong() {
        let e = makeEngine()
        e.start()
        XCTAssertEqual(e.phase, .playing)
        XCTAssertEqual(e.currentSong?.id, 1)
        XCTAssertEqual(e.currentCategory, "R1")
        XCTAssertFalse(e.isFinalRound)
    }

    func testRevealThenAwardGivesOnePointAndAdvances() {
        let e = makeEngine()
        e.start()
        e.reveal()
        XCTAssertEqual(e.phase, .revealed)
        e.award(playerId: 1)
        XCTAssertEqual(e.players[1].score, 1)
        XCTAssertEqual(e.currentSong?.id, 2) // advanced within round
        XCTAssertEqual(e.phase, .playing)
    }

    func testNobodyAwardsNoPoints() {
        let e = makeEngine()
        e.start(); e.reveal()
        e.award(playerId: nil)
        XCTAssertEqual(e.players.map(\.score), [0, 0])
        XCTAssertEqual(e.currentSong?.id, 2)
    }

    func testFinalRoundIsDoublePoints() {
        let e = makeEngine()
        e.start()
        e.reveal(); e.award(playerId: 0) // song 1 -> +1 (Dad=1)
        e.reveal(); e.award(playerId: 0) // song 2 -> +1 (Dad=2), advances to final round
        XCTAssertTrue(e.isFinalRound)
        XCTAssertEqual(e.currentSong?.id, 3)
        e.reveal(); e.award(playerId: 0) // final -> +2 (Dad=4)
        XCTAssertEqual(e.players[0].score, 4)
        XCTAssertEqual(e.phase, .finished)
    }

    func testWinnerIsHighestScore() {
        let e = makeEngine()
        e.start()
        e.reveal(); e.award(playerId: 1)
        e.reveal(); e.award(playerId: 1)
        e.reveal(); e.award(playerId: 0)
        XCTAssertEqual(e.phase, .finished)
        XCTAssertEqual(e.winner?.id, 1)
    }
}
