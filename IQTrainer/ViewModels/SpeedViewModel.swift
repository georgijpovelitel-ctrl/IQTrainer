import Foundation

struct SpeedViewModel: GameProtocol {
    private var quiz: QuizProgress
    private var generator: SpeedGenerator
    private var elapsed: TimeInterval = 0
    private var totalSeconds: TimeInterval = 0
    private(set) var puzzle: SpeedPuzzle
    private(set) var picked = Set<Int>()

    init(seed: UInt64, daily: Bool) {
        var source = SpeedGenerator(seed: seed)
        puzzle = source.make(index: 0)
        generator = source
        quiz = QuizProgress(daily: daily)
    }

    var questionIndex: Int { quiz.index }
    var isComplete: Bool { quiz.finished(15) }
    var caption: String { quiz.label(15) }
    var solution: String { "Зелёным отмечен ответ" }

    mutating func startSession() {
        quiz = QuizProgress(daily: quiz.daily)
        picked = []
        elapsed = 0
        totalSeconds = 0
    }

    mutating func advance(by seconds: TimeInterval) -> Feedback {
        elapsed += seconds
        return .ignored
    }

    mutating func submitAnswer(_ answer: Int) -> Feedback {
        guard puzzle.symbols.indices.contains(answer) else { return .ignored }
        if picked.remove(answer) != nil { return .selected }
        picked.insert(answer)
        guard picked.count == puzzle.targets.count else { return .selected }
        totalSeconds += elapsed
        return quiz.report.record(picked == puzzle.targets)
    }

    mutating func nextQuestion() {
        quiz.moveForward()
        picked = []
        elapsed = 0
        puzzle = generator.make(index: quiz.index)
    }

    func endSession() -> Report {
        var final = quiz.report
        if final.trials > 0 {
            let mean = totalSeconds / Double(final.trials)
            final.metrics.meanSeconds = mean
            final.weight = 2.5 / max(2.5, mean)
        }
        return final
    }
}
