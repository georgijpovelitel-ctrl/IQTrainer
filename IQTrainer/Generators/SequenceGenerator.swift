import Foundation

struct NumberPuzzle: Equatable {
    let visible: [Int]
    let choices: [Int]
    let answer: Int
    let rule: String
}

struct SequenceGenerator {
    private var rng: SeededRandom

    init(seed: UInt64) { rng = SeededRandom(seed: seed) }

    mutating func make(index: Int) -> NumberPuzzle {
        let n = 5 + rng.int(2)
        let difficulty = min(index, 9)
        let kind = [0, 0, 1, 3, 2, 1, 3, 2, 4, 4][difficulty]
        let start = 1 + rng.int(5 + difficulty)
        var numbers = [start]
        let rule: String
        switch kind {
        case 0:
            let delta = 2 + rng.int(4 + difficulty * 3)
            rule = "Прибавляй \(delta)"
            while numbers.count < n { numbers.append(numbers[numbers.count - 1] + delta) }
        case 1:
            let factor = difficulty > 4 ? 3 + rng.int(2) : 2
            rule = "Умножай на \(factor)"
            while numbers.count < n { numbers.append(numbers[numbers.count - 1] * factor) }
        case 2:
            numbers.append(start + 1 + rng.int(6))
            rule = "Сложи два предыдущих числа"
            while numbers.count < n {
                let i = numbers.count
                numbers.append(numbers[i - 1] + numbers[i - 2])
            }
        case 3:
            rule = "Квадраты подряд"
            numbers = (start..<(start + n)).map { $0 * $0 }
        default:
            let step = 2 + rng.int(7)
            let mult = difficulty == 8 ? 2 : 3
            rule = "По очереди +\(step) и ×\(mult)"
            numbers = [step + start]
            while numbers.count < 6 {
                let previous = numbers[numbers.count - 1]
                numbers.append(numbers.count.isMultiple(of: 2) ? previous * mult : previous + step)
            }
        }
        let target = numbers.removeLast()
        let previous = numbers[numbers.count - 1]
        let gap = max(2, target - previous)
        let offsets = rng.shuffle([1, -1, 2, -2, gap, -gap + 1, max(3, gap / 2), 3, 5])
        var choices = [Int]()
        for delta in offsets {
            let candidate = target + delta
            if candidate > previous && !choices.contains(candidate) { choices.append(candidate) }
            if choices.count == 3 { break }
        }
        let answer = rng.int(4)
        choices.insert(target, at: answer)
        return NumberPuzzle(visible: numbers, choices: choices, answer: answer, rule: rule)
    }
}
