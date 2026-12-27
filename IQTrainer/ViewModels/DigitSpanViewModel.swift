import Foundation

struct DigitSpanViewModel: GameProtocol {
    static let erase = -1
    static let confirm = -2
    let reverse: Bool
    private let daily: Bool
    private var generator: MemoryGenerator
    private var elapsed: TimeInterval = 0
    private var report = Report()
    private(set) var digits = [Int]()
    private(set) var input = [Int]()
    private(set) var errors = 0
    private(set) var length = 3
    private(set) var maximum = 0

    init(seed: UInt64, daily: Bool, reverse: Bool) {
        self.daily = daily
        self.reverse = reverse
        generator = MemoryGenerator(seed: seed)
    }

    var position: Int { Int(elapsed) }
    var presenting: Bool { position < digits.count }
    var isComplete: Bool { !daily && errors >= 2 }
    var expected: [Int] { reverse ? Array(digits.reversed()) : digits }
    var solution: String { expected.map(String.init).joined(separator: " ") }
    var caption: String { "Длина \(digits.count)  ·  Рекорд сессии \(maximum)" }

    mutating func startSession() {
        report = Report()
        length = 3
        maximum = 0
        errors = 0
        nextQuestion()
    }

    mutating func nextQuestion() {
        if daily && errors >= 2 {
            length = 3
            errors = 0
        }
        digits = generator.digits(length: length)
        elapsed = 0
        input = []
    }

    mutating func advance(by seconds: TimeInterval) -> Feedback {
        if presenting { elapsed += seconds }
        return .ignored
    }

    mutating func submitAnswer(_ answer: Int) -> Feedback {
        guard !presenting, !isComplete else { return .ignored }
        switch answer {
        case 0...9 where input.count < digits.count:
            input.append(answer)
            return .selected
        case Self.erase where !input.isEmpty:
            input.removeLast()
            return .selected
        case Self.confirm where input.count == digits.count:
            let success = input == expected
            if success {
                maximum = max(maximum, digits.count)
                length += 1
                errors = 0
            } else {
                errors += 1
            }
            return report.record(success)
        default:
            return .ignored
        }
    }

    func endSession() -> Report {
        var final = report
        final.metrics.span = maximum
        final.metrics.reverse = reverse
        final.weight = min(1, Double(maximum) / 7)
        return final
    }
}
