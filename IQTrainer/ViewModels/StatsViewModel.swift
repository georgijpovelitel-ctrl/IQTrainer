import Foundation

struct StatsViewModel {
    struct Point: Identifiable {
        let date: Date
        let average: Double
        var id: Date { date }
    }

    let history: [GameResult]
    let days: Int
    let game: GameType
    var today = Date()
    var calendar = Calendar.current

    var start: Date {
        let day = calendar.startOfDay(for: today)
        return calendar.date(byAdding: .day, value: 1 - days, to: day) ?? day
    }

    var end: Date {
        calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: today)) ?? today
    }

    var series: [Point] {
        let first = start, last = end
        let filtered = history.filter { $0.game == game && $0.date >= first && $0.date < last }
        let groups = Dictionary(grouping: filtered) { calendar.startOfDay(for: $0.date) }
        return groups.map { day, values in
            let sum = values.reduce(0) { $0 + $1.score }
            return Point(date: day, average: Double(sum) / Double(values.count))
        }.sorted { $0.date < $1.date }
    }

    // Последняя оценка каждой сыгранной игры имеет одинаковый вес.
    var index: Int? {
        let latest = GameType.allCases.compactMap { type in
            history.last(where: { $0.game == type })?.score
        }
        guard !latest.isEmpty else { return nil }
        return min(160, max(0, Int((1.6 * Double(latest.reduce(0, +)) / Double(latest.count)).rounded())))
    }
}
