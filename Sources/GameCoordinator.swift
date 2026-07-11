import Foundation
import SwiftUI

enum PrepState: Equatable { case idle, downloading, ready, failed(String) }

@MainActor
final class GameCoordinator: ObservableObject {
    @Published var players: [Player]
    @Published var prepProgress: Double = 0
    @Published var prepState: PrepState = .idle
    @Published private(set) var engine: GameEngine

    private let resolver = PreviewResolver()
    private let downloader = ClipDownloader(cacheDir: ClipDownloader.defaultCacheDir)
    private let audio = AudioPlayer()
    private let voice = HostVoice()
    private var readySongs: [Song] = []
    private let clipSeconds: Double = 15

    init(playerNames: [String] = ["Dad", "Player 2", "Player 3"]) {
        self.players = playerNames.enumerated().map { Player(id: $0.offset, name: $0.element) }
        self.engine = GameEngine(players: [], rounds: [])
        audio.configureSession()
    }

    /// Resolve + download every catalog clip on wifi. Skips songs that fail; keeps the rest.
    func prepare() async {
        prepState = .downloading
        prepProgress = 0
        readySongs = []
        let all = SongCatalog.all
        guard !all.isEmpty else { prepState = .failed("No songs in catalog"); return }
        var done = 0
        for song in all {
            do {
                let url = try await resolver.previewURL(for: song.id)
                _ = try await downloader.download(trackId: song.id, from: url)
                readySongs.append(song)
            } catch {
                // Skip this song; a few misses are fine.
            }
            done += 1
            prepProgress = Double(done) / Double(all.count)
        }
        if readySongs.isEmpty {
            prepState = .failed("Could not download any clips. Check wifi.")
        } else {
            prepState = .ready
        }
    }

    func startGame() {
        let rounds = SongCatalog.rounds(from: readySongs)
        engine = GameEngine(players: players, rounds: rounds)
        engine.start()
        playCurrentClip()
    }

    func playCurrentClip() {
        guard let song = engine.currentSong else { return }
        voice.say(voice.categoryCall(song.category))
        let file = downloader.localURL(for: song.id)
        // Give the host a beat to announce, then play the clip.
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) { [weak self] in
            guard let self else { return }
            self.audio.play(fileURL: file, seconds: self.clipSeconds) {
                self.audio.playSFX(.buzzer)
            }
        }
    }

    func revealCurrent() {
        guard let song = engine.currentSong else { return }
        audio.stop()
        engine.reveal()
        voice.say(voice.reveal(song))
    }

    func award(_ playerId: Int?) {
        let name = playerId.flatMap { pid in engine.players.first(where: { $0.id == pid })?.name }
        let final = engine.isFinalRound
        engine.award(playerId: playerId)
        if playerId != nil { audio.playSFX(final ? .applause : .airhorn) }
        voice.say(voice.trashTalk(winnerName: name))
        if engine.phase == .finished {
            if let w = engine.winner {
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                    self?.voice.say(self?.voice.crowning(w.name) ?? "")
                    self?.audio.playSFX(.applause)
                }
            }
        } else {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) { [weak self] in
                self?.playCurrentClip()
            }
        }
    }
}
