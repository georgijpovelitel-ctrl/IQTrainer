import Foundation

struct Stimulus: Equatable {
    let cell: Int
    let letter: String
    let match: Bool
}

struct MemoryGenerator {
    private var rng: SeededRandom

    init(seed: UInt64) { rng = SeededRandom(seed: seed) }

    mutating func digits(length: Int) -> [Int] {
        (0..<length).map { _ in rng.int(10) }
    }

    mutating func stimuli(n: Int, count: Int) -> [Stimulus] {
        precondition(n > 0 && count > n)
        let letters = ["А", "В", "Д", "К", "Л", "М", "Р", "Т", "Ф", "Я"]
        let matches = Set(rng.shuffle(Array(n..<count)).prefix((count - n + 1) / 3))
        var items = [Stimulus]()
        for i in 0..<count {
            let target = matches.contains(i)
            let cell: Int
            if i < n {
                cell = rng.int(9)
            } else {
                let prior = items[i - n].cell
                cell = target ? prior : (prior + 1 + rng.int(8)) % 9
            }
            items.append(Stimulus(cell: cell, letter: letters[rng.int(letters.count)], match: target))
        }
        return items
    }
}
