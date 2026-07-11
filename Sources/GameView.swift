import SwiftUI

struct GameView: View {
    @ObservedObject var coord: GameCoordinator
    @ObservedObject private var engine: GameEngine

    init(coord: GameCoordinator) {
        self.coord = coord
        self._engine = ObservedObject(wrappedValue: coord.engine)
    }

    var body: some View {
        Group {
            if engine.phase == .finished {
                ChampionView(engine: engine)
            } else {
                gameBody
            }
        }
    }

    private var gameBody: some View {
        VStack(spacing: 20) {
            // Scoreboard
            HStack {
                ForEach(engine.players) { p in
                    VStack {
                        Text(p.name).font(.headline).lineLimit(1)
                        Text("\(p.score)").font(.system(size: 40, weight: .black))
                    }.frame(maxWidth: .infinity)
                }
            }.padding(.top)

            Text(engine.isFinalRound ? "FINAL ROUND · DOUBLE POINTS" : (engine.currentCategory ?? ""))
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundStyle(engine.isFinalRound ? .orange : .primary)
                .multilineTextAlignment(.center)

            Spacer()

            if engine.phase == .playing {
                Button {
                    coord.revealCurrent()
                } label: {
                    Text("REVEAL").font(.system(size: 34, weight: .black))
                        .frame(maxWidth: .infinity, minHeight: 120)
                }.buttonStyle(.borderedProminent).tint(.blue).padding(.horizontal)
            } else if engine.phase == .revealed {
                if let s = engine.currentSong {
                    Text("\(s.title) — \(s.artist) (\(String(s.year)))")
                        .font(.title3).multilineTextAlignment(.center)
                }
                Text("Who got it?").font(.headline)
                VStack(spacing: 12) {
                    ForEach(engine.players) { p in
                        Button { coord.award(p.id) } label: {
                            Text(p.name).font(.title2.bold())
                                .frame(maxWidth: .infinity, minHeight: 64)
                        }.buttonStyle(.borderedProminent).tint(.green)
                    }
                    Button { coord.award(nil) } label: {
                        Text("Nobody").frame(maxWidth: .infinity, minHeight: 56)
                    }.buttonStyle(.bordered).tint(.gray)
                }.padding(.horizontal)
            }
            Spacer()
        }
    }
}
