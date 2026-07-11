import SwiftUI

struct StartView: View {
    @StateObject private var coord = GameCoordinator()
    @State private var go = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Text("AUX WAR")
                    .font(.system(size: 52, weight: .black, design: .rounded))
                    .padding(.top, 24)

                VStack(spacing: 12) {
                    ForEach($coord.players) { $p in
                        TextField("Name", text: $p.name)
                            .textFieldStyle(.roundedBorder)
                            .font(.title3)
                    }
                }.padding(.horizontal)

                switch coord.prepState {
                case .idle:
                    Button("Download clips (do this on wifi)") {
                        Task { await coord.prepare() }
                    }.buttonStyle(.borderedProminent).font(.title3)
                case .downloading:
                    VStack(spacing: 8) {
                        ProgressView(value: coord.prepProgress)
                        Text("Downloading… \(Int(coord.prepProgress * 100))%")
                    }.padding(.horizontal)
                case .ready:
                    Button("START GAME") {
                        coord.startGame()   // build + start engine BEFORE navigating,
                        go = true            // so GameView captures the started engine
                    }
                        .buttonStyle(.borderedProminent).tint(.green)
                        .font(.system(size: 24, weight: .black))
                case .failed(let msg):
                    Text(msg).foregroundStyle(.red).multilineTextAlignment(.center)
                    Button("Retry") { Task { await coord.prepare() } }
                }
                Spacer()
            }
            .navigationDestination(isPresented: $go) {
                GameView(coord: coord).navigationBarBackButtonHidden(true)
            }
        }
    }
}

#Preview { StartView() }
