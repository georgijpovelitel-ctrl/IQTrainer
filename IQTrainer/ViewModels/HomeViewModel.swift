import Foundation

struct HomeViewModel {
    private let storage: StorageManager
    private(set) var history: [GameResult] = []
    private(set) var unreadable = false
    var warning: String?

    init(storage: StorageManager = StorageManager()) {
        self.storage = storage
        do {
            history = try storage.load()
        } catch {
            unreadable = true
            warning = "Не удалось прочитать историю. Исходный файл сохранён. До сброса результаты останутся только в памяти."
        }
    }

    var nextN: Int {
        guard let last = history.last(where: { $0.game == .nBack }),
              let n = last.metrics.n else { return 2 }
        return min(10, max(2, n + (last.accuracy > 0.8 ? 1 : 0)))
    }

    func level(for game: GameType) -> Int {
        if game == .nBack { return nextN }
        let points = history.filter { $0.game == game }.reduce(0) { $0 + $1.score }
        return 1 + points / 250
    }

    func best(for game: GameType) -> Int? {
        history.filter { $0.game == game }.map(\.score).max()
    }

    mutating func append(_ results: [GameResult]) {
        history.append(contentsOf: results)
        guard !unreadable else {
            warning = "История недоступна. Этот результат останется в памяти до закрытия приложения."
            return
        }
        do {
            try storage.save(history)
            warning = nil
        } catch {
            warning = "Не удалось сохранить результат на устройстве. Проверь свободное место."
        }
    }

    mutating func reset() {
        do {
            try storage.save([])
            history = []
            unreadable = false
            warning = nil
        } catch {
            warning = "Не удалось сбросить историю. Результаты оставлены без изменений."
        }
    }
}
