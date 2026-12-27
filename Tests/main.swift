import Foundation

func check(_ condition: @autoclosure () -> Bool, _ info: String = #function, line: Int = #line) {
    if !condition() { fatalError("Проверка не пройдена: \(info), строка \(line)") }
}

func checkGenerators() {
    for seed in UInt64(0)..<300 {
        var matrix = MatrixGenerator(seed: seed)
        var replay = MatrixGenerator(seed: seed)
        var spatial = FigureGenerator(seed: seed)
        var sequence = SequenceGenerator(seed: seed)
        var speed = SpeedGenerator(seed: seed)
        var memory = MemoryGenerator(seed: seed)
        for i in 0..<15 {
            let p = matrix.make(index: i)
            check(p == replay.make(index: i))
            check(p.cells.count == 8 && p.choices.count == 6 && Set(p.choices).count == 6)
            let cells = p.cells + [p.choices[p.answer]]
            check(p.rules == min(3, 1 + i / 3))
            for line in [[0, 1, 2], [3, 4, 5], [6, 7, 8], [0, 3, 6], [1, 4, 7], [2, 5, 8]] {
                let a = cells[line[0]], b = cells[line[1]], c = cells[line[2]]
                check((a.dots ^ b.dots) == c.dots)
                check((a.rotation + c.rotation) % 4 == (2 * b.rotation) % 4)
                check((a.count + c.count + b.count) % 3 == 0)
                let colors = max(2, Set(cells.map(\.color)).count)
                check((a.color + c.color) % colors == (2 * b.color) % colors)
            }
            let figure = spatial.make(index: i)
            check(figure.choices.count == 4 && Set(figure.choices).count == 4)
            let matches = figure.choices.indices.filter {
                figure.choices[$0].canonical == figure.source.canonical
            }
            check(matches == [figure.answer])
            check(figure.choices[figure.answer] != figure.source)
            let seq = sequence.make(index: i)
            check(Set(seq.choices).count == 4 && seq.choices.count == 4)
            check((4...5).contains(seq.visible.count))
            let values = seq.visible + [seq.choices[seq.answer]]
            for j in 2..<values.count {
                let a = values[j-2], b = values[j-1], c = values[j]
                switch i {
                case 0, 1: check(c - b == b - a)
                case 2, 5: check(c * a == b * b)
                case 3, 6: check(c - b == b - a + 2)
                case 4, 7: check(c == a + b)
                default:
                    check(j.isMultiple(of: 2) ? c == b * (i == 8 ? 2 : 3) : c - b == values[1] - values[0])
                }
            }
            let find = speed.make(index: i)
            check((12...16).contains(find.symbols.count) && find.pair == i.isMultiple(of: 2))
            let groups = Dictionary(grouping: find.symbols.indices) { find.symbols[$0] }
            check(groups.count == (find.pair ? find.symbols.count - 1 : 2))
            let right = groups.values.filter { $0.count == (find.pair ? 2 : 1) }
            check(right.count == 1 && Set(right[0]) == find.targets)
            let n = 2 + i % 9
            let items = memory.stimuli(n: n, count: n + 20)
            check(items.filter(\.match).count == 7)
            for j in n..<items.count { check(items[j].match == (items[j].cell == items[j - n].cell)) }
        }
    }
    print("OK · 300 начальных значений × 15 наборов задач")
}

func checkMemory() {
    var back = NBackViewModel(seed: 40, daily: false, level: 2)
    back.startSession()
    check(back.submitAnswer(1) == .ignored)
    for item in back.items {
        if item.match {
            check(back.submitAnswer(1) == .selected)
            check(back.submitAnswer(1) == .ignored)
        }
        _ = back.advance(by: 2)
    }
    let perfect = back.endSession()
    check(perfect.correct == 20 && perfect.metrics.hits == 7)
    check(perfect.metrics.misses == 0 && perfect.metrics.falseAlarms == 0)
    back.startSession()
    for item in back.items {
        if !item.match { _ = back.submitAnswer(1) }
        _ = back.advance(by: 2)
    }
    let failed = back.endSession()
    check(failed.correct == 0 && failed.metrics.misses == 7 && failed.metrics.falseAlarms == 13)
    for reverse in [true, false] {
        var digits = DigitSpanViewModel(seed: 2, daily: false, reverse: reverse)
        digits.startSession()
        for success in [true, false, true, false, false] {
            check(digits.submitAnswer(0) == .ignored)
            _ = digits.advance(by: Double(digits.digits.count))
            var answer = reverse ? Array(digits.digits.reversed()) : digits.digits
            if !success { answer[0] = (answer[0] + 1) % 10 }
            for value in answer { check(digits.submitAnswer(value) == .selected) }
            check(digits.submitAnswer(DigitSpanViewModel.confirm) == (success ? .correct : .wrong))
            if !digits.isComplete { digits.nextQuestion() }
        }
        check(digits.maximum == 4 && digits.isComplete && digits.endSession().trials == 5)
    }
    print("OK · память, ошибки, разминка и обратный порядок")
}

func checkSessions() -> [GameResult] {
    for kind in [GameType.matrix, .sequences, .speed, .spatial] {
        var session = SessionViewModel(route: .init(game: kind, n: 2, seed: 1))
        session.start()
        let count = kind == .speed ? 15 : 10
        for _ in 0..<count {
            session.advance(by: 1)
            switch session.game {
            case let game as MatrixViewModel: session.submitAnswer(game.puzzle.answer)
            case let game as SequencesViewModel: session.submitAnswer(game.puzzle.answer)
            case let game as SpatialViewModel: session.submitAnswer(game.puzzle.answer)
            case let game as SpeedViewModel:
                for i in game.puzzle.targets { session.submitAnswer(i) }
            default: fatalError("Неожиданный экран")
            }
            check(session.feedback == .correct && session.submitAnswer(0) == .ignored)
            session.advance(by: 0.55)
        }
        check(session.phase == .results && session.results.count == 1)
        check(session.results[0].score == 100 && session.results[0].trials == count)
        if kind == .speed { check(session.results[0].metrics.meanSeconds == 1) }
    }
    var matrix = SessionViewModel(route: .init(game: .matrix, n: 2, seed: 1))
    matrix.start()
    matrix.advance(by: 60)
    check(matrix.locked && matrix.feedback == .wrong)
    matrix.advance(by: 600)
    check(matrix.phase == .results && matrix.results[0].trials == 10)
    var spatial = SessionViewModel(route: .init(game: .spatial, n: 2, seed: 1))
    spatial.start()
    spatial.advance(by: 60)
    check(spatial.phase == .results && spatial.results[0].accuracy == 0)
    var daily = SessionViewModel(route: .init(game: nil, n: 2, seed: 4))
    daily.start()
    daily.pause()
    daily.advance(by: 600)
    check(daily.elapsed == 0 && daily.submitAnswer(0) == .ignored)
    daily.resume()
    for _ in 0..<6000 { daily.advance(by: 0.05) }
    check(daily.phase == .results && daily.results.map(\.game) == GameType.allCases)
    check(daily.results.allSatisfy { $0.daily && abs($0.duration - 50) < 0.00001 })
    check(daily.results[1].trials == 23 && daily.results[1].metrics.misses == 8)
    print("OK · полные игры, повторные нажатия, тайм-ауты и 300 секунд ежедневной сессии")
    return daily.results
}

func checkStorage(_ results: [GameResult]) throws {
    let dir = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
    defer { try? FileManager.default.removeItem(at: dir) }
    let storage = StorageManager(url: dir.appending(path: "test.json"))
    var home = HomeViewModel(storage: storage)
    check(home.history.isEmpty)
    home.append(results)
    check(HomeViewModel(storage: storage).history == results)
    home.reset()
    check(HomeViewModel(storage: storage).history.isEmpty)
    for correct in [16, 17] {
        let report = Report(correct: correct, trials: 20, metrics: .init(n: 2))
        home.append([GameResult(game: .nBack, report: report, duration: 44, daily: false)])
        check(home.nextN == (correct == 16 ? 2 : 3))
    }
    let now = Date()
    let older = Calendar.current.date(byAdding: .day, value: -12, to: now) ?? now
    let report = Report(correct: 10, trials: 10)
    home.append([GameResult(game: .matrix, report: report, duration: 40, daily: false, date: older)])
    check(home.best(for: .matrix) == 100)
    let week = StatsViewModel(history: home.history, days: 7, game: .matrix, today: now)
    let month = StatsViewModel(history: home.history, days: 30, game: .matrix, today: now)
    check(week.series.isEmpty && month.series.count == 1 && month.index == 148)
    let damaged = Data("bad JSON".utf8)
    try damaged.write(to: storage.url)
    var recovery = HomeViewModel(storage: storage)
    recovery.append(results)
    let unchanged = try Data(contentsOf: storage.url)
    check(recovery.warning != nil && unchanged == damaged)
    recovery.reset()
    check(recovery.warning == nil && recovery.history.isEmpty)
    print("OK · JSON, записи, восстановление, графики, индекс и уровень N-back")
}

func checkActiveDailyGame() {
    var session = SessionViewModel(route: .init(game: nil, n: 3, seed: 88))
    session.reverse = true
    session.start()
    guard let matrix = session.game as? MatrixViewModel else { fatalError("Матрица") }
    session.submitAnswer(matrix.puzzle.answer)
    session.advance(by: 50)
    for _ in 0..<25 {
        guard let nBack = session.game as? NBackViewModel else { fatalError("N-back") }
        if nBack.current.match { session.submitAnswer(1) }
        session.advance(by: 2)
    }
    for _ in 0..<5 {
        guard let digits = session.game as? DigitSpanViewModel else { fatalError("Память на цифры") }
        session.advance(by: Double(digits.digits.count))
        for value in digits.digits.reversed() { session.submitAnswer(value) }
        session.submitAnswer(DigitSpanViewModel.confirm)
        session.advance(by: 0.55)
    }
    session.advance(by: 50 - session.elapsed)
    guard let speed = session.game as? SpeedViewModel else { fatalError("Скорость") }
    session.advance(by: 1.25)
    for i in speed.puzzle.targets { session.submitAnswer(i) }
    session.advance(by: 50 - session.elapsed)
    guard let spatial = session.game as? SpatialViewModel else { fatalError("Поворот") }
    session.submitAnswer(spatial.puzzle.answer)
    session.advance(by: 50)
    guard let numbers = session.game as? SequencesViewModel else { fatalError("Ряд") }
    session.submitAnswer(numbers.puzzle.answer)
    session.advance(by: 50)
    check(session.phase == .results && session.results.count == 6)
    check(session.results.reduce(0) { $0 + $1.score } == 600)
    check(session.results[2].metrics.span == 7 && session.results[2].metrics.reverse == true)
    check(session.results[3].metrics.meanSeconds == 1.25)
    print("OK · ежедневная игра с ответами, 600 из 600 и все шесть переходов")
}

checkGenerators()
checkMemory()
checkActiveDailyGame()
try checkStorage(checkSessions())
