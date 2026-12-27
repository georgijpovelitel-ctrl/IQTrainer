import Foundation

struct NBackViewModel: GameProtocol {
    let n: Int
    let items: [Stimulus]
    private var report = Report()
    private var elapsed: TimeInterval = 0
    private(set) var index = 0
    private(set) var selected = false

    init(seed: UInt64, daily: Bool, level: Int) {
        let distance = min(10, max(2, level))
        n = distance
        var generator = MemoryGenerator(seed: seed)
        items = generator.stimuli(n: distance, count: daily ? 25 : distance + 20)
    }

    var isComplete: Bool { index >= items.count }
    var current: Stimulus { items[min(index, items.count - 1)] }
    var warmup: Bool { index < n }
    var caption: String {
        if warmup { return "Разминка · \(index + 1) из \(n)" }
        return "Проверка \(min(index + 1, items.count) - n) из \(items.count - n)"
    }
    var fraction: Double { min(1, elapsed / 2) }

    mutating func startSession() {
        index = 0
        elapsed = 0
        selected = false
        report = Report(metrics: .init(n: n, hits: 0, misses: 0, falseAlarms: 0))
    }

    mutating func submitAnswer(_ answer: Int) -> Feedback {
        guard !isComplete, !warmup, !selected, answer == 1 else { return .ignored }
        selected = true
        return .selected
    }

    mutating func advance(by seconds: TimeInterval) -> Feedback {
        elapsed += seconds
        while elapsed + 0.0000001 >= 2 && !isComplete {
            elapsed = max(0, elapsed - 2)
            if !warmup {
                if current.match {
                    if selected { report.metrics.hits? += 1 }
                    else { report.metrics.misses? += 1 }
                } else if selected {
                    report.metrics.falseAlarms? += 1
                }
                _ = report.record(selected == current.match)
            }
            selected = false
            index += 1
        }
        return .ignored
    }

    func endSession() -> Report { report }
}
