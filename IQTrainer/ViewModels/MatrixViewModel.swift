import Foundation

struct MatrixViewModel: GameProtocol {
    private var generator: MatrixGenerator
    private var quiz: QuizProgress
    private(set) var puzzle: MatrixPuzzle
    private(set) var remaining: TimeInterval = 60
    private(set) var picked: Int?

    init(seed: UInt64, daily: Bool) {
        var source = MatrixGenerator(seed: seed)
        puzzle = source.make(index: 0)
        generator = source
        quiz = QuizProgress(daily: daily)
    }

    var questionIndex: Int { quiz.index }
    var isComplete: Bool { quiz.finished(10) }
    var caption: String { quiz.label(10) }
    var solution: String { "Вариант \(puzzle.answer + 1)" }

    mutating func startSession() {
        quiz = QuizProgress(daily: quiz.daily)
        remaining = 60
        picked = nil
    }

    mutating func advance(by seconds: TimeInterval) -> Feedback {
        remaining = max(0, remaining - seconds)
        if remaining == 0 { return quiz.report.record(false) }
        return .ignored
    }

    mutating func submitAnswer(_ answer: Int) -> Feedback {
        guard puzzle.choices.indices.contains(answer), picked == nil else { return .ignored }
        picked = answer
        return quiz.report.record(answer == puzzle.answer)
    }

    mutating func nextQuestion() {
        quiz.moveForward()
        picked = nil
        remaining = 60
        puzzle = generator.make(index: quiz.index)
    }

    func endSession() -> Report { quiz.report }
}
