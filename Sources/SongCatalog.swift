import Foundation

enum SongCatalog {
    /// Real curated data is populated in Task 8. Placeholder keeps the app compiling.
    static let all: [Song] = []

    /// Group songs into rounds by category, preserving first-seen category order.
    static func rounds(from songs: [Song] = SongCatalog.all) -> [[Song]] {
        var order: [String] = []
        var buckets: [String: [Song]] = [:]
        for song in songs {
            if buckets[song.category] == nil { order.append(song.category) }
            buckets[song.category, default: []].append(song)
        }
        return order.map { buckets[$0]! }
    }
}
