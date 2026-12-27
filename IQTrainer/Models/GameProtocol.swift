import Foundation

enum Feedback: Equatable {
    case ignored, selected, correct, wrong

    var locksInput: Bool { self == .correct || self == .wrong }
}

protocol GameProtocol {
    var isComplete: Bool { get }
    var caption: String { get }
    var solution: String { get }
    mutating func startSession()
    mutating func submitAnswer(_ answer: Int) -> Feedback
    mutating func advance(by seconds: TimeInterval) -> Feedback
    mutating func nextQuestion()
    func endSession() -> Report
}

extension GameProtocol {
    var solution: String { "" }
    mutating func advance(by seconds: TimeInterval) -> Feedback { .ignored }
    mutating func nextQuestion() {}
}

struct QuizProgress {
    let daily: Bool
    var report = Report()
    private(set) var index = 0
    mutating func moveForward() { index = report.trials }
    func finished(_ target: Int) -> Bool { !daily && report.trials >= target }
    func label(_ target: Int) -> String {
        daily ? "Задание \(index + 1)" : "Задание \(min(index + 1, target)) из \(target)"
    }
}
