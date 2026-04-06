import UIKit

final class TaskDetailsViewController: UIViewController {
    private let task: TodoItem

    private let scrollView = UIScrollView()
    private let contentStackView = UIStackView()
    private let titleLabel = UILabel()
    private let timeLabel = UILabel()
    private let descriptionTitleLabel = UILabel()
    private let descriptionLabel = UILabel()

    init(task: TodoItem) {
        self.task = task
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
        configureHierarchy()
        configureLayout()
        configureContent()
    }

    private func configureView() {
        view.backgroundColor = .systemBackground
        navigationItem.title = "Описание дела"
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .close, target: self, action: #selector(closeTapped))
    }

    private func configureHierarchy() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStackView.translatesAutoresizingMaskIntoConstraints = false
        contentStackView.axis = .vertical
        contentStackView.spacing = 16

        titleLabel.font = .preferredFont(forTextStyle: .title1)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.numberOfLines = 0

        timeLabel.font = .preferredFont(forTextStyle: .headline)
        timeLabel.adjustsFontForContentSizeCategory = true
        timeLabel.textColor = .systemBlue

        descriptionTitleLabel.font = .preferredFont(forTextStyle: .headline)
        descriptionTitleLabel.adjustsFontForContentSizeCategory = true
        descriptionTitleLabel.text = "Краткое описание"

        descriptionLabel.font = .preferredFont(forTextStyle: .body)
        descriptionLabel.adjustsFontForContentSizeCategory = true
        descriptionLabel.numberOfLines = 0
        descriptionLabel.textColor = .secondaryLabel

        view.addSubview(scrollView)
        scrollView.addSubview(contentStackView)
        [titleLabel, timeLabel, descriptionTitleLabel, descriptionLabel].forEach(contentStackView.addArrangedSubview)
    }

    private func configureLayout() {
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 24),
            contentStackView.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 20),
            contentStackView.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -20),
            contentStackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
        ])
    }

    private func configureContent() {
        let dateFormatter = DateFormatter()
        dateFormatter.locale = Locale(identifier: "ru_RU")
        dateFormatter.dateStyle = .medium

        titleLabel.text = task.name
        timeLabel.text = "\(dateFormatter.string(from: task.startDate)), \(task.timeRangeText)"
        descriptionLabel.text = task.description
    }

    @objc
    private func closeTapped() {
        dismiss(animated: true)
    }
}
