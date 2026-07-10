import Foundation

enum PreviewResolverError: Error { case noResults, badURL }

struct PreviewResolver {
    var session: URLSession = .shared

    static func parsePreviewURL(from data: Data) throws -> URL {
        struct Response: Decodable {
            struct Item: Decodable { let previewUrl: String? }
            let results: [Item]
        }
        let decoded = try JSONDecoder().decode(Response.self, from: data)
        guard let first = decoded.results.first, let s = first.previewUrl else {
            throw PreviewResolverError.noResults
        }
        guard let url = URL(string: s) else { throw PreviewResolverError.badURL }
        return url
    }

    func previewURL(for trackId: Int) async throws -> URL {
        guard let url = URL(string: "https://itunes.apple.com/lookup?id=\(trackId)&entity=song") else {
            throw PreviewResolverError.badURL
        }
        let (data, _) = try await session.data(from: url)
        return try Self.parsePreviewURL(from: data)
    }
}
