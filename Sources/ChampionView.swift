import SwiftUI

struct ChampionView: View {
    @ObservedObject var engine: GameEngine

    var body: some View {
        VStack(spacing: 24) {
            Text("🏆").font(.system(size: 90))
            Text("CHAMPION").font(.system(size: 30, weight: .black, design: .rounded))
            if let w = engine.winner {
                Text(w.name).font(.system(size: 48, weight: .black)).foregroundStyle(.orange)
                Text("\(w.score) points").font(.title2)
            }
            Divider().padding(.vertical)
            ForEach(engine.players.sorted { $0.score > $1.score }) { p in
                HStack {
                    Text(p.name).font(.title3)
                    Spacer()
                    Text("\(p.score)").font(.title3.bold())
                }.padding(.horizontal, 40)
            }
        }.padding()
    }
}
