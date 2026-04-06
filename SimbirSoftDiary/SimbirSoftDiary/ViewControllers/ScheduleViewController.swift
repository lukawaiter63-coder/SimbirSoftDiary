import UIKit

final class ScheduleViewController: UIViewController {
    private struct CalendarDay: Hashable {
        let date: Date
        let dayNumber: String
        let isCurrentMonth: Bool
        let isToday: Bool
        let hasTasks: Bool
    }

    private struct HourSlot {
        let startDate: Date
        let endDate: Date
        let tasks: [TodoItem]

        var title: String {
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            return "\(formatter.string(from: startDate)) - \(formatter.string(from: endDate))"
        }
    }

    private let repository = TodoRepository()
    private var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = Locale(identifier: "ru_RU")
        calendar.firstWeekday = 2
        return calendar
    }()

    private var tasks: [TodoItem] = []
    private var calendarDays: [CalendarDay] = []
    private var hourSlots: [HourSlot] = []
    private var daysWithTasks = Set<Date>()
    private var displayedMonth = Date()
    private var selectedDate = Date()

    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let titleLabel = UILabel()
    private let calendarCardView = UIView()
    private let monthLabel = UILabel()
    private let previousMonthButton = UIButton(type: .system)
    private let nextMonthButton = UIButton(type: .system)
    private let weekdayStackView = UIStackView()
    private lazy var collectionViewLayout: UICollectionViewFlowLayout = {
        let layout = UICollectionViewFlowLayout()
        layout.minimumInteritemSpacing = 8
        layout.minimumLineSpacing = 8
        return layout
    }()
    private lazy var collectionView: UICollectionView = {
        let collectionView = UICollectionView(frame: .zero, collectionViewLayout: collectionViewLayout)
        collectionView.backgroundColor = .clear
        collectionView.allowsSelection = true
        collectionView.showsVerticalScrollIndicator = false
        collectionView.register(CalendarDayCell.self, forCellWithReuseIdentifier: CalendarDayCell.reuseIdentifier)
        collectionView.dataSource = self
        collectionView.delegate = self
        return collectionView
    }()
    private let agendaTitleLabel = UILabel()
    private let daySummaryLabel = UILabel()
    private let tableContainerView = UIView()
    private lazy var tableView: UITableView = {
        let tableView = UITableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.showsVerticalScrollIndicator = false
        tableView.isScrollEnabled = false
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 84
        tableView.register(TimeSlotCell.self, forCellReuseIdentifier: TimeSlotCell.reuseIdentifier)
        tableView.dataSource = self
        return tableView
    }()
    private var collectionHeightConstraint: NSLayoutConstraint?
    private var tableHeightConstraint: NSLayoutConstraint?

    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
        configureHierarchy()
        configureLayout()
        configureActions()
        loadTasks()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let totalSpacing = collectionViewLayout.minimumInteritemSpacing * 6
        let availableWidth = max(collectionView.bounds.width - totalSpacing, 0)
        let side = floor(availableWidth / 7)
        if side > 0, collectionViewLayout.itemSize.width != side {
            collectionViewLayout.itemSize = CGSize(width: side, height: 44)
            collectionViewLayout.invalidateLayout()
        }
        updateTableHeight()
    }

    private func configureView() {
        view.backgroundColor = UIColor(red: 0.95, green: 0.97, blue: 0.99, alpha: 1)
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
    }

    private func configureActions() {
        let addButton = UIButton(type: .system)
        addButton.translatesAutoresizingMaskIntoConstraints = false
        addButton.tintColor = .white
        addButton.backgroundColor = .systemBlue
        addButton.layer.cornerRadius = 28
        addButton.layer.cornerCurve = .continuous
        addButton.setImage(UIImage(systemName: "plus"), for: .normal)
        addButton.addTarget(self, action: #selector(openCreateTask), for: .touchUpInside)

        view.addSubview(addButton)

        NSLayoutConstraint.activate([
            addButton.widthAnchor.constraint(equalToConstant: 56),
            addButton.heightAnchor.constraint(equalToConstant: 56),
            addButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            addButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -20),
        ])
    }

    private func configureHierarchy() {
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .preferredFont(forTextStyle: .largeTitle)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.textColor = .label
        titleLabel.text = "Ежедневник"

        calendarCardView.translatesAutoresizingMaskIntoConstraints = false
        calendarCardView.backgroundColor = .secondarySystemBackground
        calendarCardView.layer.cornerRadius = 24
        calendarCardView.layer.cornerCurve = .continuous

        monthLabel.translatesAutoresizingMaskIntoConstraints = false
        monthLabel.font = .preferredFont(forTextStyle: .title2)
        monthLabel.adjustsFontForContentSizeCategory = true
        monthLabel.textColor = .label

        [previousMonthButton, nextMonthButton].forEach { button in
            button.translatesAutoresizingMaskIntoConstraints = false
            button.tintColor = .systemBlue
            button.titleLabel?.font = .preferredFont(forTextStyle: .headline)
            button.widthAnchor.constraint(equalToConstant: 36).isActive = true
            button.heightAnchor.constraint(equalToConstant: 36).isActive = true
        }

        previousMonthButton.setTitle("‹", for: .normal)
        nextMonthButton.setTitle("›", for: .normal)
        previousMonthButton.addTarget(self, action: #selector(showPreviousMonth), for: .touchUpInside)
        nextMonthButton.addTarget(self, action: #selector(showNextMonth), for: .touchUpInside)

        weekdayStackView.translatesAutoresizingMaskIntoConstraints = false
        weekdayStackView.axis = .horizontal
        weekdayStackView.distribution = .fillEqually
        weekdayStackView.spacing = 8

        ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"].forEach { title in
            let label = UILabel()
            label.font = .preferredFont(forTextStyle: .footnote)
            label.adjustsFontForContentSizeCategory = true
            label.textAlignment = .center
            label.textColor = .secondaryLabel
            label.text = title
            weekdayStackView.addArrangedSubview(label)
        }

        collectionView.translatesAutoresizingMaskIntoConstraints = false

        agendaTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        agendaTitleLabel.font = .preferredFont(forTextStyle: .title3)
        agendaTitleLabel.adjustsFontForContentSizeCategory = true
        agendaTitleLabel.textColor = .label
        agendaTitleLabel.text = "Дела по часам"

        daySummaryLabel.translatesAutoresizingMaskIntoConstraints = false
        daySummaryLabel.font = .preferredFont(forTextStyle: .subheadline)
        daySummaryLabel.adjustsFontForContentSizeCategory = true
        daySummaryLabel.numberOfLines = 0
        daySummaryLabel.textColor = .secondaryLabel

        tableContainerView.translatesAutoresizingMaskIntoConstraints = false
        tableContainerView.backgroundColor = .secondarySystemBackground
        tableContainerView.layer.cornerRadius = 24
        tableContainerView.layer.cornerCurve = .continuous

        tableView.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(titleLabel)
        contentView.addSubview(calendarCardView)
        calendarCardView.addSubview(monthLabel)
        calendarCardView.addSubview(previousMonthButton)
        calendarCardView.addSubview(nextMonthButton)
        calendarCardView.addSubview(weekdayStackView)
        calendarCardView.addSubview(collectionView)
        contentView.addSubview(agendaTitleLabel)
        contentView.addSubview(daySummaryLabel)
        contentView.addSubview(tableContainerView)
        tableContainerView.addSubview(tableView)
    }

    private func configureLayout() {
        collectionHeightConstraint = collectionView.heightAnchor.constraint(equalToConstant: 0)
        collectionHeightConstraint?.isActive = true
        tableHeightConstraint = tableView.heightAnchor.constraint(equalToConstant: 0)
        tableHeightConstraint?.isActive = true

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.frameLayoutGuide.widthAnchor),

            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            calendarCardView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 16),
            calendarCardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            calendarCardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),

            previousMonthButton.topAnchor.constraint(equalTo: calendarCardView.topAnchor, constant: 20),
            previousMonthButton.leadingAnchor.constraint(equalTo: calendarCardView.leadingAnchor, constant: 16),

            nextMonthButton.centerYAnchor.constraint(equalTo: previousMonthButton.centerYAnchor),
            nextMonthButton.trailingAnchor.constraint(equalTo: calendarCardView.trailingAnchor, constant: -16),

            monthLabel.centerYAnchor.constraint(equalTo: previousMonthButton.centerYAnchor),
            monthLabel.leadingAnchor.constraint(greaterThanOrEqualTo: previousMonthButton.trailingAnchor, constant: 12),
            monthLabel.trailingAnchor.constraint(lessThanOrEqualTo: nextMonthButton.leadingAnchor, constant: -12),
            monthLabel.centerXAnchor.constraint(equalTo: calendarCardView.centerXAnchor),

            weekdayStackView.topAnchor.constraint(equalTo: previousMonthButton.bottomAnchor, constant: 18),
            weekdayStackView.leadingAnchor.constraint(equalTo: calendarCardView.leadingAnchor, constant: 16),
            weekdayStackView.trailingAnchor.constraint(equalTo: calendarCardView.trailingAnchor, constant: -16),

            collectionView.topAnchor.constraint(equalTo: weekdayStackView.bottomAnchor, constant: 12),
            collectionView.leadingAnchor.constraint(equalTo: calendarCardView.leadingAnchor, constant: 16),
            collectionView.trailingAnchor.constraint(equalTo: calendarCardView.trailingAnchor, constant: -16),
            collectionView.bottomAnchor.constraint(equalTo: calendarCardView.bottomAnchor, constant: -16),

            agendaTitleLabel.topAnchor.constraint(equalTo: calendarCardView.bottomAnchor, constant: 24),
            agendaTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            agendaTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            daySummaryLabel.topAnchor.constraint(equalTo: agendaTitleLabel.bottomAnchor, constant: 4),
            daySummaryLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            daySummaryLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),

            tableContainerView.topAnchor.constraint(equalTo: daySummaryLabel.bottomAnchor, constant: 12),
            tableContainerView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            tableContainerView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            tableContainerView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -100),

            tableView.topAnchor.constraint(equalTo: tableContainerView.topAnchor, constant: 12),
            tableView.leadingAnchor.constraint(equalTo: tableContainerView.leadingAnchor, constant: 12),
            tableView.trailingAnchor.constraint(equalTo: tableContainerView.trailingAnchor, constant: -12),
            tableView.bottomAnchor.constraint(equalTo: tableContainerView.bottomAnchor, constant: -12),
        ])
    }

    private func loadTasks() {
        tasks = repository.fetchTasks()
        daysWithTasks = Set(tasks.map { calendar.startOfDay(for: $0.startDate) })
        let initialDate = tasks.first.map { calendar.startOfDay(for: $0.startDate) } ?? calendar.startOfDay(for: Date())
        displayedMonth = startOfMonth(for: initialDate)
        selectedDate = initialDate
        reloadContent()
    }

    private func reloadContent() {
        monthLabel.text = monthFormatter.string(from: displayedMonth)
        calendarDays = makeCalendarDays(for: displayedMonth)
        hourSlots = makeHourSlots(for: selectedDate)
        let rows = max(Int(ceil(Double(calendarDays.count) / 7.0)), 1)
        collectionHeightConstraint?.constant = CGFloat(rows) * 44 + CGFloat(max(rows - 1, 0)) * collectionViewLayout.minimumLineSpacing
        daySummaryLabel.text = makeSummaryText()
        collectionView.reloadData()
        tableView.reloadData()
        updateTableHeight()
    }

    private func makeSummaryText() -> String {
        let tasksCount = hourSlots.reduce(0) { $0 + $1.tasks.count }
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateStyle = .full
        let suffix = tasksCount == 0
            ? "Свободный день. Выбери дату с голубой точкой или нажми +, чтобы создать дело."
            : "Задач: \(tasksCount). Нажми на карточку дела, чтобы открыть второй экран с подробным описанием."
        return "\(formatter.string(from: selectedDate).capitalized)\n\(suffix)"
    }

    private func makeCalendarDays(for month: Date) -> [CalendarDay] {
        guard
            let monthInterval = calendar.dateInterval(of: .month, for: month),
            let daysRange = calendar.range(of: .day, in: .month, for: month)
        else {
            return []
        }

        let firstDayOfMonth = monthInterval.start
        let weekday = calendar.component(.weekday, from: firstDayOfMonth)
        let leadingDays = (weekday - calendar.firstWeekday + 7) % 7
        var result: [CalendarDay] = []

        if leadingDays > 0 {
            for offset in stride(from: leadingDays, to: 0, by: -1) {
                guard let date = calendar.date(byAdding: .day, value: -offset, to: firstDayOfMonth) else { continue }
                result.append(makeCalendarDay(for: date, isCurrentMonth: false))
            }
        }

        for day in daysRange {
            guard let date = calendar.date(byAdding: .day, value: day - 1, to: firstDayOfMonth) else { continue }
            result.append(makeCalendarDay(for: date, isCurrentMonth: true))
        }

        while result.count % 7 != 0 {
            let trailingOffset = result.count - (leadingDays + daysRange.count)
            guard let date = calendar.date(byAdding: .day, value: trailingOffset, to: monthInterval.end) else { break }
            result.append(makeCalendarDay(for: date, isCurrentMonth: false))
        }

        return result
    }

    private func makeCalendarDay(for date: Date, isCurrentMonth: Bool) -> CalendarDay {
        CalendarDay(
            date: date,
            dayNumber: String(calendar.component(.day, from: date)),
            isCurrentMonth: isCurrentMonth,
            isToday: calendar.isDateInToday(date),
            hasTasks: daysWithTasks.contains(calendar.startOfDay(for: date))
        )
    }

    private func makeHourSlots(for day: Date) -> [HourSlot] {
        let startOfDay = calendar.startOfDay(for: day)
        let tasksForDay = tasks.filter { calendar.isDate($0.startDate, inSameDayAs: startOfDay) }

        return (0..<24).compactMap { hour in
            guard
                let intervalStart = calendar.date(byAdding: .hour, value: hour, to: startOfDay),
                let intervalEnd = calendar.date(byAdding: .hour, value: 1, to: intervalStart)
            else {
                return nil
            }

            let slotTasks = tasksForDay.filter {
                $0.startDate >= intervalStart && $0.startDate < intervalEnd
            }

            return HourSlot(startDate: intervalStart, endDate: intervalEnd, tasks: slotTasks)
        }
    }

    private func startOfMonth(for date: Date) -> Date {
        let components = calendar.dateComponents([.year, .month], from: date)
        return calendar.date(from: components) ?? date
    }

    @objc
    private func showPreviousMonth() {
        guard let previous = calendar.date(byAdding: .month, value: -1, to: displayedMonth) else { return }
        displayedMonth = startOfMonth(for: previous)
        reloadContent()
    }

    @objc
    private func showNextMonth() {
        guard let next = calendar.date(byAdding: .month, value: 1, to: displayedMonth) else { return }
        displayedMonth = startOfMonth(for: next)
        reloadContent()
    }

    private func openDetails(for task: TodoItem) {
        let detailsViewController = TaskDetailsViewController(task: task)
        let navigationController = UINavigationController(rootViewController: detailsViewController)
        if #available(iOS 15.0, *), let sheet = navigationController.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
        }
        present(navigationController, animated: true)
    }

    @objc
    private func openCreateTask() {
        let viewController = CreateTaskViewController(selectedDate: selectedDate)
        viewController.delegate = self
        let navigationController = UINavigationController(rootViewController: viewController)
        if #available(iOS 15.0, *), let sheet = navigationController.sheetPresentationController {
            sheet.detents = [.large()]
        }
        present(navigationController, animated: true)
    }

    private var monthFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "LLLL yyyy"
        return formatter
    }

    private func updateTableHeight() {
        tableView.layoutIfNeeded()
        tableHeightConstraint?.constant = tableView.contentSize.height
    }
}

extension ScheduleViewController: UICollectionViewDataSource, UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        calendarDays.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CalendarDayCell.reuseIdentifier, for: indexPath) as? CalendarDayCell else {
            return UICollectionViewCell()
        }

        let day = calendarDays[indexPath.item]
        cell.configure(
            dayNumber: day.dayNumber,
            isSelected: calendar.isDate(day.date, inSameDayAs: selectedDate),
            isCurrentMonth: day.isCurrentMonth,
            isToday: day.isToday,
            hasTasks: day.hasTasks
        )
        return cell
    }

    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let day = calendarDays[indexPath.item]
        selectedDate = calendar.startOfDay(for: day.date)
        if !day.isCurrentMonth {
            displayedMonth = startOfMonth(for: day.date)
        }
        reloadContent()
    }
}

extension ScheduleViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        hourSlots.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: TimeSlotCell.reuseIdentifier, for: indexPath) as? TimeSlotCell else {
            return UITableViewCell()
        }

        let slot = hourSlots[indexPath.row]
        cell.configure(timeRange: slot.title, tasks: slot.tasks) { [weak self] task in
            self?.openDetails(for: task)
        }
        return cell
    }
}

extension ScheduleViewController: CreateTaskViewControllerDelegate {
    func createTaskViewController(_ viewController: CreateTaskViewController, didCreate task: TodoItem) {
        do {
            try repository.addTask(task)
            tasks = repository.fetchTasks()
            daysWithTasks = Set(tasks.map { calendar.startOfDay(for: $0.startDate) })
            selectedDate = calendar.startOfDay(for: task.startDate)
            displayedMonth = startOfMonth(for: task.startDate)
            reloadContent()
        } catch {
            let alert = UIAlertController(title: "Не удалось сохранить дело", message: error.localizedDescription, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Ок", style: .default))
            present(alert, animated: true)
        }
    }
}
