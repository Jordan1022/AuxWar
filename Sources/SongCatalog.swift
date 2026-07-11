import Foundation

enum SongCatalog {
    /// Curated setlist. trackIds resolved via scripts/resolve_setlist.py.
    /// Entry order defines round order; "Surf & Summer" is last = final round (double points).
    static let all: [Song] = [
        // Current Hits
        Song(id: 1752214923, title: "Espresso", artist: "Sabrina Carpenter", year: 2024, category: "Current Hits"),
        Song(id: 1781353929, title: "Not Like Us", artist: "Kendrick Lamar", year: 2024, category: "Current Hits"),
        Song(id: 1724488124, title: "Beautiful Things", artist: "Benson Boone", year: 2024, category: "Current Hits"),
        Song(id: 1749591722, title: "A Bar Song (Tipsy)", artist: "Shaboozey", year: 2024, category: "Current Hits"),
        Song(id: 1739659142, title: "BIRDS OF A FEATHER", artist: "Billie Eilish", year: 2024, category: "Current Hits"),
        Song(id: 1793663645, title: "Ordinary", artist: "Alex Warren", year: 2024, category: "Current Hits"),
        // 2010s Rap
        Song(id: 1421658123, title: "SICKO MODE", artist: "Travis Scott", year: 2018, category: "2010s Rap"),
        Song(id: 1440882165, title: "HUMBLE.", artist: "Kendrick Lamar", year: 2017, category: "2010s Rap"),
        Song(id: 1406109863, title: "God's Plan", artist: "Drake", year: 2018, category: "2010s Rap"),
        Song(id: 1253125872, title: "Mask Off", artist: "Future", year: 2017, category: "2010s Rap"),
        Song(id: 1440889023, title: "Congratulations (feat. Quavo)", artist: "Post Malone", year: 2016, category: "2010s Rap"),
        Song(id: 1468166468, title: "Old Town Road", artist: "Lil Nas X", year: 2018, category: "2010s Rap"),
        // Classic Rock
        Song(id: 1440891171, title: "Mr. Brightside", artist: "The Killers", year: 2003, category: "Classic Rock"),
        Song(id: 1377826892, title: "Sweet Child O' Mine", artist: "Guns N' Roses", year: 1987, category: "Classic Rock"),
        Song(id: 169003415, title: "Don't Stop Believin'", artist: "Journey", year: 1981, category: "Classic Rock"),
        Song(id: 574050602, title: "Back In Black", artist: "AC/DC", year: 1980, category: "Classic Rock"),
        Song(id: 1440650711, title: "Bohemian Rhapsody", artist: "Queen", year: 1975, category: "Classic Rock"),
        Song(id: 1422955211, title: "Livin' On a Prayer", artist: "Bon Jovi", year: 1986, category: "Classic Rock"),
        // One-Hit Wonders
        Song(id: 380907765, title: "Take On Me", artist: "a-ha", year: 1985, category: "One-Hit Wonders"),
        Song(id: 1490914106, title: "Come On Eileen", artist: "Dexys Midnight Runners", year: 1982, category: "One-Hit Wonders"),
        Song(id: 1440754487, title: "Somebody That I Used to Know", artist: "Gotye", year: 2011, category: "One-Hit Wonders"),
        Song(id: 1445144527, title: "Gangnam Style", artist: "PSY", year: 2012, category: "One-Hit Wonders"),
        Song(id: 716691562, title: "Ice Ice Baby", artist: "Vanilla Ice", year: 1990, category: "One-Hit Wonders"),
        // Movie/TV Themes
        Song(id: 1484413134, title: "Ghostbusters", artist: "Ray Parker Jr.", year: 1984, category: "Movie/TV Themes"),
        Song(id: 254685026, title: "Eye of the Tiger", artist: "Survivor", year: 1982, category: "Movie/TV Themes"),
        Song(id: 405600299, title: "Footloose", artist: "Kenny Loggins", year: 1984, category: "Movie/TV Themes"),
        Song(id: 373221221, title: "I'll Be There for You (Theme from Friends)", artist: "The Rembrandts", year: 1995, category: "Movie/TV Themes"),
        Song(id: 387193955, title: "Danger Zone", artist: "Kenny Loggins", year: 1986, category: "Movie/TV Themes"),
        // Surf & Summer — final round
        Song(id: 725823658, title: "Surfin' U.S.A.", artist: "The Beach Boys", year: 1963, category: "Surf & Summer"),
        Song(id: 1443657491, title: "Wipe Out", artist: "The Surfaris", year: 1963, category: "Surf & Summer"),
        Song(id: 1440868258, title: "Island In the Sun", artist: "Weezer", year: 2001, category: "Surf & Summer"),
        Song(id: 1440839501, title: "Santeria", artist: "Sublime", year: 1996, category: "Surf & Summer"),
        Song(id: 723501674, title: "Walking On Sunshine", artist: "Katrina and the Waves", year: 1985, category: "Surf & Summer"),
    ]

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
