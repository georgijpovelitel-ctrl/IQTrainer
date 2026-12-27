import Foundation

// SplitMix64. Собственные выбор и перемешивание для повторяемости между версиями Swift.
struct SeededRandom: RandomNumberGenerator {
    private var state: UInt64

    init(seed: UInt64) { state = seed }

    mutating func next() -> UInt64 {
        state &+= 0x9E3779B97F4A7C15
        var value = state
        value = (value ^ (value >> 30)) &* 0xBF58476D1CE4E5B9
        value = (value ^ (value >> 27)) &* 0x94D049BB133111EB
        return value ^ (value >> 31)
    }

    mutating func int(_ count: Int) -> Int {
        precondition(count > 0)
        let bound = UInt64(count)
        let threshold = (0 &- bound) % bound
        var value = next()
        while value < threshold { value = next() }
        return Int(value % bound)
    }

    mutating func shuffle<T>(_ values: [T]) -> [T] {
        var output = values
        for i in output.indices.dropFirst().reversed() {
            output.swapAt(i, int(i + 1))
        }
        return output
    }
}
