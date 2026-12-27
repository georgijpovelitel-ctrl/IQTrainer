import Foundation

struct SequencesViewModel: GameProtocol {
    private var generator: SequenceGenerator
    private var quiz: QuizProgress
    private(set) var puzzle: NumberPuzzle
    private(set) var picked: Int?

    init(seed: UInt64, daily: Bool) {
        var source = SequenceGenerator(seed: seed)
        puzzle = source.make(index: 0)
        generator = source
        quiz = QuizProgress(daily: daily)
    }

    var questionIndex: Int { quiz.index }
    var isComplete: Bool { quiz.finished(10) }
    var caption: String { quiz.label(10) }
    var solution: String { "\(puzzle.choices[puzzle.answer]) · \(puzzle.rule)" }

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

    func endSession() -> Report { quiz.report }
}
