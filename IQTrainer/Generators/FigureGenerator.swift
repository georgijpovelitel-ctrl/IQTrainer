import Foundation

struct Polyline: Hashable {
    // Направления по часовой стрелке, начиная с движения вправо.
    let segments: [Int]

    func rotated(_ turns: Int) -> Polyline {
        Polyline(segments: segments.map { ($0 + turns) % 4 })
    }

    var mirrored: Polyline { Polyline(segments: segments.map { (4 - $0) % 4 }) }
    var canonical: [Int] { rotated(4 - segments[0]).segments }
}

struct FigurePuzzle: Equatable {
    let source: Polyline
    let choices: [Polyline]
    let answer: Int
}

struct FigureGenerator {
    private var rng: SeededRandom

    init(seed: UInt64) { rng = SeededRandom(seed: seed) }

    mutating func make(index: Int) -> FigurePuzzle {
        let length = min(5, 3 + index / 3)
        var shapes = [[Int]]()
        for code in 0..<(1 << (length - 1)) {
            var path = [0]
            var x = 1, y = 0
            var visited: Set<Int> = [0, 1]
            for i in 0..<(length - 1) {
                let turn = code & (1 << i) == 0 ? 1 : 3
                let direction = (path[i] + turn) % 4
                x += [1, 0, -1, 0][direction]
                y += [0, 1, 0, -1][direction]
                if !visited.insert(x + 16 * y).inserted { break }
                path.append(direction)
            }
            if path.count == length { shapes.append(path) }
        }
        let base = Polyline(segments: shapes[rng.int(shapes.count)])
        let source = base.rotated(rng.int(4))
        let copy = source.rotated(1 + rng.int(3))
        var pool: [Polyline] = []
        for shape in shapes where shape != base.segments && shape != base.mirrored.segments {
            pool.append(Polyline(segments: shape).rotated(rng.int(4)))
        }
        var choices = Array(rng.shuffle(pool).prefix(2))
        choices.append(source.mirrored.rotated(rng.int(4)))
        let answer = rng.int(4)
        choices = rng.shuffle(choices)
        choices.insert(copy, at: answer)
        return FigurePuzzle(source: source, choices: choices, answer: answer)
    }
}
