import Foundation

struct GameResult: Codable, Identifiable, Equatable {
    let id: UUID
    let date: Date
    let game: GameType
    let score: Int
    let accuracy: Double
    let duration: TimeInterval
    let daily: Bool
    let trials: Int
    let correct: Int
    let metrics: Metrics

    struct Metrics: Codable, Equatable {
        var n: Int?
        var hits: Int?
        var misses: Int?
        var falseAlarms: Int?
        var span: Int?
        var reverse: Bool?
        var meanSeconds: Double?
    }

    init(game: GameType, report: Report, duration: TimeInterval, daily: Bool, date: Date = Date()) {
        id = UUID()
        self.date = date
        self.game = game
        score = report.points
        accuracy = report.accuracy
        self.duration = max(0, duration)
        self.daily = daily
        trials = report.trials
        correct = report.correct
        metrics = report.metrics
    }
}

struct Report {
    var correct = 0
    var trials = 0
    var metrics = GameResult.Metrics()
    var weight = 1.0

    var accuracy: Double { trials > 0 ? Double(correct) / Double(trials) : 0 }
    var points: Int { Int((100 * min(1, max(0, accuracy * weight))).rounded()) }

    mutating func record(_ success: Bool) -> Feedback {
        trials += 1
        if success { correct += 1 }
        return success ? .correct : .wrong
    }
}
