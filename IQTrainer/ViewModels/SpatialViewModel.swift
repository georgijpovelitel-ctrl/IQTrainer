import Foundation

struct SpatialViewModel: GameProtocol {
    private var generator: FigureGenerator
    private var quiz: QuizProgress
    private(set) var puzzle: FigurePuzzle
    private(set) var picked: Int?

    init(seed: UInt64, daily: Bool) {
        var source = FigureGenerator(seed: seed)
        puzzle = source.make(index: 0)
        generator = source
        quiz = QuizProgress(daily: daily)
    }

    var questionIndex: Int { quiz.index }
    var isComplete: Bool { quiz.finished(10) }
    var caption: String { quiz.label(10) }
    var solution: String { "Вариант \(puzzle.answer + 1)" }

    mutating func startSession() {
        picked = nil
        quiz = QuizProgress(daily: quiz.daily)
    }

    mutating func submitAnswer(_ answer: Int) -> Feedback {
        guard puzzle.choices.indices.contains(answer), picked == nil else { return .ignored }
        picked = answer
        return quiz.report.record(answer == puzzle.answer)
    }

    mutating func nextQuestion() {
        quiz.moveForward()
        picked = nil
        puzzle = generator.make(index: quiz.index)
    }

    func endSession() -> Report {
        var final = quiz.report
        if !quiz.daily { final.trials = 10 }
        return final
    }
}
