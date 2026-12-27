import Foundation

struct StorageManager {
    let url: URL

    init(url: URL? = nil) {
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        self.url = url ?? documents.appending(path: "IQTrainer-history.json")
    }

    func load() throws -> [GameResult] {
        guard FileManager.default.fileExists(atPath: url.path(percentEncoded: false)) else { return [] }
        return try JSONDecoder().decode([GameResult].self, from: Data(contentsOf: url))
    }

    func save(_ history: [GameResult]) throws {
        let data = try JSONEncoder().encode(history)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try data.write(to: url, options: .atomic)
    }
}
