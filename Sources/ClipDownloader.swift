import Foundation

actor ClipDownloader {
    let cacheDir: URL
    private let fm = FileManager.default

    init(cacheDir: URL) {
        self.cacheDir = cacheDir
        try? fm.createDirectory(at: cacheDir, withIntermediateDirectories: true)
    }

    nonisolated func localURL(for trackId: Int) -> URL {
        cacheDir.appendingPathComponent("\(trackId).m4a")
    }

    func isCached(_ trackId: Int) -> Bool {
        fm.fileExists(atPath: localURL(for: trackId).path)
    }

    /// Downloads the preview to `cacheDir/<trackId>.m4a`. Skips network if already present.
    @discardableResult
    func download(trackId: Int, from url: URL) async throws -> URL {
        let dest = localURL(for: trackId)
        if fm.fileExists(atPath: dest.path) { return dest }
        let (tmp, _) = try await URLSession.shared.download(from: url)
        if fm.fileExists(atPath: dest.path) { try? fm.removeItem(at: dest) }
        try fm.moveItem(at: tmp, to: dest)
        return dest
    }

    /// Standard app cache location for clips.
    static var defaultCacheDir: URL {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("clips", isDirectory: true)
    }
}
