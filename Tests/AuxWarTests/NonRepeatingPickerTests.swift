import XCTest
@testable import AuxWar

final class NonRepeatingPickerTests: XCTestCase {
    func testNeverRepeatsImmediately() {
        var picker = NonRepeatingPicker(count: 3)
        // Deterministic roll that always tries to return 0; picker must avoid repeats.
        var picks: [Int] = []
        for _ in 0..<6 { picks.append(picker.next { _ in 0 }) }
        for i in 1..<picks.count {
            XCTAssertNotEqual(picks[i], picks[i - 1], "adjacent picks must differ")
        }
    }

    func testSingleElementAlwaysReturnsZero() {
        var picker = NonRepeatingPicker(count: 1)
        XCTAssertEqual(picker.next { _ in 0 }, 0)
        XCTAssertEqual(picker.next { _ in 0 }, 0)
    }
}
