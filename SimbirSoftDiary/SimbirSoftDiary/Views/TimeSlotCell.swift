import UIKit

final class TimeSlotCell: UITableViewCell {
    static let reuseIdentifier = "TimeSlotCell"

    private let cardView = UIView()
    private let timeLabel = UILabel()
    private let tasksStackView = UIStackView()
    private var onTaskSelected: ((TodoItem) -> Void)?
    private var buttonTasks: [Int: TodoItem] = [:]

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        configureView()
        configureHierarchy()
        configureLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        onTaskSelected = nil
        buttonTasks = [:]
        tasksStackView.arrangedSubviews.forEach { view in
            tasksStackView.removeArrangedSubview(view)
            view.removeFromSuperview()
        }
    }

    func configure(timeRange: String, tasks: [TodoItem], onTaskSelected: @escaping (TodoItem) -> Void) {
        self.onTaskSelected = onTaskSelected
        timeLabel.text = timeRange

        if tasks.isEmpty {
            let label = UILabel()
            label.font = .preferredFont(forTextStyle: .subheadline)
            label.adjustsFontForContentSizeCategory = true
            label.numberOfLines = 0
            label.textColor = .tertiaryLabel
            label.text = "Свободный час"
            tasksStackView.addArrangedSubview(label)
            return
        }

        tasks.enumerated().forEach { index, task in
            let button = UIButton(type: .system)
            button.contentHorizontalAlignment = .leading
            button.titleLabel?.font = .preferredFont(forTextStyle: .body)
            button.titleLabel?.adjustsFontForContentSizeCategory = true
            button.titleLabel?.numberOfLines = 0
            button.layer.cornerRadius = 14
            button.layer.cornerCurve = .continuous
            button.backgroundColor = UIColor.systemBlue.withAlphaComponent(0.12)
            button.contentEdgeInsets = UIEdgeInsets(top: 12, left: 14, bottom: 12, right: 14)
            button.setTitle("\(task.timeRangeText)  \(task.name)", for: .normal)
            button.accessibilityHint = task.description
            button.tag = index
            buttonTasks[index] = task
            button.addTarget(self, action: #selector(taskButtonTapped(_:)), for: .touchUpInside)
            tasksStackView.addArrangedSubview(button)
        }
    }

    @objc
    private func taskButtonTapped(_ sender: UIButton) {
        guard let task = buttonTasks[sender.tag] else { return }
        onTaskSelected?(task)
    }

    private func configureView() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        cardView.translatesAutoresizingMaskIntoConstraints = false
        cardView.backgroundColor = .systemBackground
        cardView.layer.cornerRadius = 18
        cardView.layer.cornerCurve = .continuous
    }

    private func configureHierarchy() {
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        timeLabel.font = .preferredFont(forTextStyle: .headline)
        timeLabel.adjustsFontForContentSizeCategory = true
        timeLabel.textColor = .label

        tasksStackView.translatesAutoresizingMaskIntoConstraints = false
        tasksStackView.axis = .vertical
        tasksStackView.spacing = 8

        contentView.addSubview(cardView)
        cardView.addSubview(timeLabel)
        cardView.addSubview(tasksStackView)
    }

    private func configureLayout() {
        NSLayoutConstraint.activate([
            cardView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor),
            cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor),
            cardView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),

            timeLabel.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 16),
            timeLabel.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            timeLabel.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),

            tasksStackView.topAnchor.constraint(equalTo: timeLabel.bottomAnchor, constant: 12),
            tasksStackView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 16),
            tasksStackView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -16),
            tasksStackView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -16),
        ])
    }
}
