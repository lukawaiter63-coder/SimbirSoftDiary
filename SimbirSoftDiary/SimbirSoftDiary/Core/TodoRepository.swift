import Foundation

final class TodoRepository {
    private let storage: TaskStoring
    private var tasks: [TodoItem]

    init(storage: TaskStoring = FileTaskStore(), seedTasks: [TodoItem] = SeedTasksFactory.makeTasks()) {
        self.storage = storage

        if let storedTasks = try? storage.loadTasks() {
            tasks = storedTasks.sorted { $0.startDate < $1.startDate }
        } else {
            tasks = seedTasks.sorted { $0.startDate < $1.startDate }
            try? storage.saveTasks(tasks)
        }
    }

    func fetchTasks() -> [TodoItem] {
        tasks.sorted { $0.startDate < $1.startDate }
    }

    func addTask(_ task: TodoItem) throws {
        tasks.append(task)
        tasks.sort { $0.startDate < $1.startDate }
        try storage.saveTasks(tasks)
    }
}

enum SeedTasksFactory {
    static func makeTasks(referenceDate: Date = Date()) -> [TodoItem] {
        let calendar = Calendar(identifier: .gregorian)
        let startOfToday = calendar.startOfDay(for: referenceDate)

        let items: [[String: Any]] = [
            makeTask(
                id: "1",
                dayOffset: 0,
                startHour: 9,
                startMinute: 0,
                endHour: 10,
                endMinute: 0,
                name: "Планирование дня",
                description: "Разобрать приоритеты, обновить список дел и подготовить задачи на ближайшие часы.",
                startOfToday: startOfToday,
                calendar: calendar
            ),
            makeTask(
                id: "2",
                dayOffset: 0,
                startHour: 14,
                startMinute: 0,
                endHour: 15,
                endMinute: 0,
                name: "Собеседование с командой",
                description: "Созвон по тестовому заданию, обсуждение архитектуры и выбор следующего технического шага.",
                startOfToday: startOfToday,
                calendar: calendar
            ),
            makeTask(
                id: "3",
                dayOffset: 0,
                startHour: 18,
                startMinute: 30,
                endHour: 19,
                endMinute: 30,
                name: "Повторить Git",
                description: "Потренировать git status, git add, git commit и посмотреть историю коммитов после рабочего блока.",
                startOfToday: startOfToday,
                calendar: calendar
            ),
            makeTask(
                id: "4",
                dayOffset: 1,
                startHour: 11,
                startMinute: 0,
                endHour: 12,
                endMinute: 0,
                name: "Экран деталей",
                description: "Сверстать экран подробного описания дела, проверить формат времени и передать корректную модель данных.",
                startOfToday: startOfToday,
                calendar: calendar
            ),
            makeTask(
                id: "5",
                dayOffset: 1,
                startHour: 16,
                startMinute: 0,
                endHour: 17,
                endMinute: 0,
                name: "Рефакторинг сервиса",
                description: "Вынести подготовку JSON и декодирование в отдельный сервисный слой, чтобы код контроллера остался компактным.",
                startOfToday: startOfToday,
                calendar: calendar
            ),
            makeTask(
                id: "6",
                dayOffset: 2,
                startHour: 10,
                startMinute: 0,
                endHour: 11,
                endMinute: 30,
                name: "Подготовка README",
                description: "Описать, как запускать проект, где лежат данные и какие этапы были выполнены в рамках тестового задания.",
                startOfToday: startOfToday,
                calendar: calendar
            ),
        ]

        let data = try? JSONSerialization.data(withJSONObject: items, options: [.prettyPrinted])
        let decoder = JSONDecoder()
        return (try? decoder.decode([TodoItem].self, from: data ?? Data("[]".utf8))) ?? []
    }

    private static func makeTask(
        id: String,
        dayOffset: Int,
        startHour: Int,
        startMinute: Int,
        endHour: Int,
        endMinute: Int,
        name: String,
        description: String,
        startOfToday: Date,
        calendar: Calendar
    ) -> [String: Any] {
        let day = calendar.date(byAdding: .day, value: dayOffset, to: startOfToday) ?? startOfToday
        let startDate = calendar.date(bySettingHour: startHour, minute: startMinute, second: 0, of: day) ?? day
        let endDate = calendar.date(bySettingHour: endHour, minute: endMinute, second: 0, of: day) ?? startDate

        return [
            "id": id,
            "date_start": Int(startDate.timeIntervalSince1970),
            "date_finish": Int(endDate.timeIntervalSince1970),
            "name": name,
            "description": description,
        ]
    }
}
