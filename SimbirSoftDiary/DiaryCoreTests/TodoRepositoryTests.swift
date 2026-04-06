import XCTest
@testable import DiaryCore

final class TodoRepositoryTests: XCTestCase {
    func testFileTaskStoreRoundTripsTasks() throws {
        let directoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let fileURL = directoryURL.appendingPathComponent("tasks.json")
        let store = FileTaskStore(fileURL: fileURL)
        let task = TodoItem(
            id: "42",
            startDate: Date(timeIntervalSince1970: 1_700_000_000),
            endDate: Date(timeIntervalSince1970: 1_700_003_600),
            name: "Roundtrip",
            description: "Check persistence"
        )

        try store.saveTasks([task])
        let loadedTasks = try store.loadTasks()

        XCTAssertEqual(loadedTasks, [task])
    }

    func testRepositorySeedsAndPersistsCreatedTask() throws {
        let directoryURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        let fileURL = directoryURL.appendingPathComponent("tasks.json")
        let store = FileTaskStore(fileURL: fileURL)
        let seededTask = TodoItem(
            id: "seed",
            startDate: Date(timeIntervalSince1970: 1_700_000_000),
            endDate: Date(timeIntervalSince1970: 1_700_003_600),
            name: "Seed",
            description: "Initial"
        )
        let newTask = TodoItem(
            id: "new",
            startDate: Date(timeIntervalSince1970: 1_700_100_000),
            endDate: Date(timeIntervalSince1970: 1_700_103_600),
            name: "Created",
            description: "Persisted"
        )

        let repository = TodoRepository(storage: store, seedTasks: [seededTask])
        XCTAssertEqual(repository.fetchTasks(), [seededTask])

        try repository.addTask(newTask)

        let reloadedRepository = TodoRepository(storage: store, seedTasks: [])
        XCTAssertEqual(reloadedRepository.fetchTasks(), [seededTask, newTask])
    }
}
