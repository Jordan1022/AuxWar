import Foundation

struct Song: Identifiable, Codable, Equatable {
    let id: Int          // iTunes trackId
    let title: String
    let artist: String
    let year: Int
    let category: String
}
