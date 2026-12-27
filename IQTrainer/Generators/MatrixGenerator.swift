import Foundation

struct MatrixCell: Hashable {
    let rotation: Int
    let color: Int
    let count: Int
    let dots: Int
}

struct MatrixPuzzle: Equatable {
    let cells: [MatrixCell]
    let choices: [MatrixCell]
    let answer: Int
    let rules: Int
}

struct MatrixGenerator {
    private var rng: SeededRandom

    init(seed: UInt64) { rng = SeededRandom(seed: seed) }

    mutating func make(index: Int) -> MatrixPuzzle {
        let level = min(3, index / 3 + 1)
        let xor = level == 3 && index % 2 == 1
        let masks = xor ? xorGrid() : [Int](repeating: 0, count: 9)
        let active = [1, 2, 4, 3, 5, 6, 7][min(index, 6)]
        let palette = 2 + rng.int(2)
        let start = rng.int(4)
        let direction = rng.int(2) == 0 ? 1 : 3
        let tint = rng.int(palette)
        let rowStep = 1 + rng.int(3)

        func cell(_ i: Int) -> MatrixCell {
            let row = i / 3
            let col = i % 3
            let angle = active & 1 == 0 ? start : (start + rowStep * row + direction * col) % 4
            let color = active & 2 == 0 ? tint : (tint + col + row) % palette
            let count = active & 4 == 0 || xor ? 1 : 1 + (row + col) % 3
            return MatrixCell(rotation: angle, color: color, count: count, dots: masks[i])
        }

        let target = cell(8)
        var pool: [MatrixCell] = []
        let dotOptions = xor ? [target.dots, target.dots ^ 1, target.dots ^ 2, target.dots ^ 4] : [0]
        for dots in dotOptions where !xor || dots != 0 {
            for turn in 0..<4 {
                for color in 0..<palette {
                    for count in 1...(xor ? 1 : 3) {
                        let other = MatrixCell(rotation: turn, color: color, count: count, dots: dots)
                        if other != target { pool.append(other) }
                    }
                }
            }
        }
        // Варианты, отличающиеся одним свойством, предпочтительнее случайных.
        let near = rng.shuffle(pool).filter { other in
            [other.color != target.color, other.count != target.count,
             other.rotation != target.rotation, other.dots != target.dots].filter { $0 }.count == 1
        }
        let distractors = Array((near + rng.shuffle(pool).filter { !near.contains($0) }).prefix(5))
        let answer = rng.int(6)
        var choices = distractors
        choices.insert(target, at: answer)
        return MatrixPuzzle(cells: (0..<8).map(cell), choices: choices, answer: answer, rules: level)
    }

    private mutating func xorGrid() -> [Int] {
        // Четыре непустых маски. Последняя строка и столбец выводятся независимо.
        while true {
            let bits = rng.shuffle(Array(1...15))
            let a = bits[0], b = bits[1], c = bits[2], d = bits[3]
            let result = [a, b, a ^ b, c, d, c ^ d, a ^ c, b ^ d, a ^ b ^ c ^ d]
            if !result.contains(0), Set(result).count == 9, (a & b) != 0 { return result }
        }
    }
}
