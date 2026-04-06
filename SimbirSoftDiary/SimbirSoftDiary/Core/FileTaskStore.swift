import Foundation

protocol TaskStoring {
    func loadTasks() throws -> [TodoItem]?
    func saveTasks(_ tasks: [TodoItem]) throws
}

struct FileTaskStore: TaskStoring {
    let fileURL: URL
    let fileManager: FileManager

    init(fileURL: URL = FileTaskStore.defaultFileURL(), fileManager: FileManager = .default) {
        self.fileURL = fileURL
        self.fileManager = fileManager
    }

    func loadTasks() throws -> [TodoItem]? {
        guard fileManager.fileExists(atPath: fileURL.path) else {
            return nil
        }

        let data = try Data(contentsOf: fileURL)
        return try Self.decoder.decode([TodoItem].self, from: data)
    }

    func saveTasks(_ tasks: [TodoItem]) throws {
        try fileManager.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try Self.encoder.encode(tasks.sorted { $0.startDate < $1.startDate })
        try data.write(to: fileURL, options: .atomic)
    }

    static func defaultFileURL(fileManager: FileManager = .default) -> URL {
        let baseURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        return baseURL
            .appendingPathComponent("SimbirSoftDiary", isDirectory: true)
            .appendingPathComponent("tasks.json")
    }

    private static var encoder: JSONEncoder {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return encoder
    }

    private static var decoder: JSONDecoder {
        JSONDecoder()
    }
}
