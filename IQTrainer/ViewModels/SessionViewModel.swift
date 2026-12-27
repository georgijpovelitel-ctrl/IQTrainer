import Foundation

struct SessionRoute: Identifiable {
    let id = UUID()
    let game: GameType?
    let n: Int
    let seed: UInt64

    init(game: GameType?, n: Int, seed: UInt64? = nil) {
        self.game = game
        self.n = n
        let now = Date()
        let calendar = Calendar.current
        let key = calendar.component(.year, from: now) * 10000
            + calendar.component(.month, from: now) * 100
            + calendar.component(.day, from: now)
        self.seed = seed ?? (game == nil ? UInt64(key) : UInt64.random(in: UInt64.min...UInt64.max))
    }
}

struct SessionViewModel {
    enum Phase { case intro, playing, paused, results }
    static let dailySeconds: TimeInterval = 50
    let route: SessionRoute
    var reverse = false
    private(set) var phase: Phase = .intro
    private(set) var round = 0
    private(set) var elapsed: TimeInterval = 0
    private(set) var feedback: Feedback = .ignored
    private(set) var results: [GameResult] = []
    private(set) var game: any GameProtocol
    private var feedbackTime: TimeInterval = 0

    init(route: SessionRoute) {
        self.route = route
        game = Self.makeGame(route: route, round: 0, reverse: false)
    }

    var daily: Bool { route.game == nil }
    var kind: GameType { route.game ?? GameType.allCases[round] }
    var locked: Bool { feedback.locksInput }
    var limit: TimeInterval? {
        if daily { return Self.dailySeconds }
        if kind == .spatial { return 60 }
        return nil
    }
    var remaining: TimeInterval? {
        if let limit { return max(0, limit - elapsed) }
        return (game as? MatrixViewModel)?.remaining
    }
    var remainingSession: TimeInterval {
        max(0, Self.dailySeconds * Double(GameType.allCases.count - round) - elapsed)
    }

    private static func makeGame(route: SessionRoute, round: Int, reverse: Bool) -> any GameProtocol {
        let type = route.game ?? GameType.allCases[round]
        let seed = route.seed &+ UInt64(round)
        let daily = route.game == nil
        switch type {
        case .matrix: return MatrixViewModel(seed: seed, daily: daily)
        case .nBack: return NBackViewModel(seed: seed, daily: daily, level: route.n)
        case .digitSpan: return DigitSpanViewModel(seed: seed, daily: daily, reverse: reverse)
        case .speed: return SpeedViewModel(seed: seed, daily: daily)
        case .spatial: return SpatialViewModel(seed: seed, daily: daily)
        case .sequences: return SequencesViewModel(seed: seed, daily: daily)
        }
    }

    mutating func start() {
        guard phase == .intro else { return }
        beginRound()
    }

    private mutating func beginRound() {
        elapsed = 0
        feedback = .ignored
        feedbackTime = 0
        game = Self.makeGame(route: route, round: round, reverse: reverse)
        game.startSession()
        phase = .playing
    }

    mutating func pause() {
        if phase == .playing { phase = .paused }
    }

    mutating func resume() {
        if phase == .paused { phase = .playing }
    }

    @discardableResult
    mutating func submitAnswer(_ answer: Int) -> Feedback {
        guard phase == .playing && !locked else { return .ignored }
        let response = game.submitAnswer(answer)
        respond(response)
        return response
    }

    private mutating func respond(_ response: Feedback) {
        guard response.locksInput else { return }
        feedback = response
        feedbackTime = response == .correct ? 0.55 : 1.4
    }

    // Время передаёт экран. Тесты прогоняют целые сессии без ожидания и таймеров.
    mutating func advance(by delta: TimeInterval) {
        guard phase == .playing, delta > 0, delta.isFinite else { return }
        var pending = delta
        while pending > 0 && phase == .playing {
            var step = pending
            if let limit { step = min(step, max(0, limit - elapsed)) }
            if locked {
                step = min(step, feedbackTime)
            } else if let matrix = game as? MatrixViewModel {
                step = min(step, matrix.remaining)
            }
            pending -= step
            elapsed += step
            if locked {
                feedbackTime -= step
                if feedbackTime <= 0 {
                    feedback = .ignored
                    if !game.isComplete { game.nextQuestion() }
                }
            } else {
                let response = game.advance(by: step)
                respond(response)
            }
            let expired = limit.map { elapsed + 0.0000001 >= $0 } ?? false
            if expired || (!daily && game.isComplete && !locked) {
                finishRound()
            }
        }
    }

    private mutating func finishRound() {
        let result = GameResult(game: kind, report: game.endSession(), duration: elapsed, daily: daily)
        results.append(result)
        if daily && round + 1 < GameType.allCases.count {
            round += 1
            beginRound()
        } else {
            phase = .results
        }
    }
}
