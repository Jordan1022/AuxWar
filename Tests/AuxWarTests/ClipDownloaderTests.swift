import XCTest
@testable import AuxWar

final class ClipDownloaderTests: XCTestCase {
    func tempDir() -> URL {
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("auxwar-test-\(UUID().uuidString)")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    func testLocalURLUsesTrackIdFilename() {
        let dir = tempDir()
        let dl = ClipDownloader(cacheDir: dir)
        XCTAssertEqual(dl.localURL(for: 42).lastPathComponent, "42.m4a")
    }

    func testIsCachedReflectsExistingFile() async {
        let dir = tempDir()
        let dl = ClipDownloader(cacheDir: dir)
        let target = dl.localURL(for: 7)
        let cachedBefore = await dl.isCached(7)
        XCTAssertFalse(cachedBefore)
        try? Data("x".utf8).write(to: target)
        let cachedAfter = await dl.isCached(7)
        XCTAssertTrue(cachedAfter)
    }

    func testDownloadSkipsWhenAlreadyCached() async throws {
        let dir = tempDir()
        let dl = ClipDownloader(cacheDir: dir)
        let target = dl.localURL(for: 99)
        try Data("already".utf8).write(to: target)
        // Passing a bogus URL proves no network call happens when cached.
        let result = try await dl.download(trackId: 99, from: URL(string: "https://invalid.invalid/none")!)
        XCTAssertEqual(result, target)
        XCTAssertEqual(try String(contentsOf: result), "already")
    }
}
