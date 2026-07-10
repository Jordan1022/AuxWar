import Foundation

struct NonRepeatingPicker {
    private let count: Int
    private var last: Int? = nil

    init(count: Int) { self.count = max(count, 1) }

    /// `roll(n)` must return a value in `0..<n`.
    mutating func next(_ roll: (Int) -> Int = { Int.random(in: 0..<$0) }) -> Int {
        guard count > 1 else { last = 0; return 0 }
        // Roll among (count-1) slots, skipping the last index to guarantee no repeat.
        var idx = roll(count - 1)
        if let last, idx >= last { idx += 1 }
        last = idx
        return idx
    }
}
