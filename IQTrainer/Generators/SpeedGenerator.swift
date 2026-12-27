import Foundation

struct SpeedPuzzle: Equatable {
    // Три формы и шесть цветов образуют 18 различных знаков.
    let symbols: [Int]
    let targets: Set<Int>
    var pair: Bool { targets.count == 2 }
}

struct SpeedGenerator {
    private var rng: SeededRandom

    init(seed: UInt64) { rng = SeededRandom(seed: seed) }

    mutating func make(index: Int) -> SpeedPuzzle {
        let count = index < 5 ? 12 : 16
        let bag = rng.shuffle(Array(0..<18))
        let symbols: [Int]
        let target: Int
        if index.isMultiple(of: 2) {
            target = bag[0]
            symbols = rng.shuffle(Array(bag.prefix(count - 1)) + [target])
        } else {
            let base = bag[0]
            let sameColor = base / 3 * 3 + (base % 3 + 1 + rng.int(2)) % 3
            let sameShape = (base + 3 * (1 + rng.int(5))) % 18
            target = rng.int(2) == 0 ? sameColor : sameShape
            symbols = rng.shuffle(Array(repeating: base, count: count - 1) + [target])
        }
        return SpeedPuzzle(symbols: symbols, targets: Set(symbols.indices.filter { symbols[$0] == target }))
    }
}
