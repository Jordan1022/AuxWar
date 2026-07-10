import Foundation

struct Player: Identifiable, Equatable {
    let id: Int
    var name: String
    var score: Int = 0
}

enum GamePhase { case idle, playing, revealed, finished }

final class GameEngine: ObservableObject {
    @Published private(set) var players: [Player]
    @Published private(set) var rounds: [[Song]]
    @Published private(set) var roundIndex: Int = 0
    @Published private(set) var songIndex: Int = 0
    @Published private(set) var phase: GamePhase = .idle

    init(players: [Player], rounds: [[Song]]) {
        self.players = players
        self.rounds = rounds
    }

    var currentSong: Song? {
        guard rounds.indices.contains(roundIndex),
              rounds[roundIndex].indices.contains(songIndex) else { return nil }
        return rounds[roundIndex][songIndex]
    }

    var currentCategory: String? { currentSong?.category }

    var isFinalRound: Bool { roundIndex == rounds.count - 1 }

    // Highest score wins; ties resolve to the later-listed player.
    var winner: Player? {
        players.reduce(nil as Player?) { best, player in
            guard let best else { return player }
            return player.score >= best.score ? player : best
        }
    }

    func start() {
        guard !rounds.isEmpty else { phase = .finished; return }
        roundIndex = 0; songIndex = 0
        phase = .playing
    }

    func reveal() {
        guard phase == .playing else { return }
        phase = .revealed
    }

    func award(playerId: Int?) {
        guard phase == .revealed else { return }
        if let pid = playerId, let i = players.firstIndex(where: { $0.id == pid }) {
            players[i].score += isFinalRound ? 2 : 1
        }
        advance()
    }

    private func advance() {
        if songIndex + 1 < rounds[roundIndex].count {
            songIndex += 1
            phase = .playing
        } else if roundIndex + 1 < rounds.count {
            roundIndex += 1
            songIndex = 0
            phase = .playing
        } else {
            phase = .finished
        }
    }
}
