import UIKit

protocol CreateTaskViewControllerDelegate: AnyObject {
    func createTaskViewController(_ viewController: CreateTaskViewController, didCreate task: TodoItem)
}

final class CreateTaskViewController: UIViewController {
    weak var delegate: CreateTaskViewControllerDelegate?

    private let selectedDate: Date
    private let calendar = Calendar(identifier: .gregorian)

    private let scrollView = UIScrollView()
    private let contentStackView = UIStackView()
    private let titleField = UITextField()
    private let startDatePicker = UIDatePicker()
    private let endDatePicker = UIDatePicker()
    private let descriptionTextView = UITextView()

    init(selectedDate: Date) {
        self.selectedDate = selectedDate
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureView()
        configureNavigationBar()
        configureHierarchy()
        configureLayout()
        configureInitialValues()
    }

    private func configureView() {
        view.backgroundColor = UIColor(red: 0.95, green: 0.97, blue: 0.99, alpha: 1)
    }

    private func configureNavigationBar() {
        navigationItem.title = "Новое дело"
        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Отмена", style: .plain, target: self, action: #selector(closeTapped))
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Сохранить", style: .done, target: self, action: #selector(saveTapped))
    }

    private func configureHierarchy() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentStackView.translatesAutoresizingMaskIntoConstraints = false
        contentStackView.axis = .vertical
        contentStackView.spacing = 20

        titleField.translatesAutoresizingMaskIntoConstraints = false
        titleField.borderStyle = .roundedRect
        titleField.placeholder = "Название дела"

        startDatePicker.translatesAutoresizingMaskIntoConstraints = false
        startDatePicker.datePickerMode = .dateAndTime
        startDatePicker.locale = Locale(identifier: "ru_RU")
        if #available(iOS 13.4, *) {
            startDatePicker.preferredDatePickerStyle = .compact
        }

        endDatePicker.translatesAutoresizingMaskIntoConstraints = false
        endDatePicker.datePickerMode = .dateAndTime
        endDatePicker.locale = Locale(identifier: "ru_RU")
        if #available(iOS 13.4, *) {
            endDatePicker.preferredDatePickerStyle = .compact
        }

        descriptionTextView.translatesAutoresizingMaskIntoConstraints = false
        descriptionTextView.font = .preferredFont(forTextStyle: .body)
        descriptionTextView.adjustsFontForContentSizeCategory = true
        descriptionTextView.backgroundColor = .secondarySystemBackground
        descriptionTextView.layer.cornerRadius = 16
        descriptionTextView.textContainerInset = UIEdgeInsets(top: 14, left: 10, bottom: 14, right: 10)
        descriptionTextView.text = "Краткое описание"
        descriptionTextView.textColor = .placeholderText
        descriptionTextView.delegate = self
        descriptionTextView.heightAnchor.constraint(equalToConstant: 160).isActive = true

        view.addSubview(scrollView)
        scrollView.addSubview(contentStackView)

        contentStackView.addArrangedSubview(makeSection(title: "Название", contentView: titleField))
        contentStackView.addArrangedSubview(makeSection(title: "Дата и время начала", contentView: startDatePicker))
        contentStackView.addArrangedSubview(makeSection(title: "Дата и время окончания", contentView: endDatePicker))
        contentStackView.addArrangedSubview(makeSection(title: "Описание", contentView: descriptionTextView))
    }

    private func configureLayout() {
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStackView.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 20),
            contentStackView.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: 16),
            contentStackView.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -16),
            contentStackView.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -24),
        ])
    }

    private func configureInitialValues() {
        let startDate = calendar.date(bySettingHour: 12, minute: 0, second: 0, of: selectedDate) ?? selectedDate
        let endDate = calendar.date(byAdding: .hour, value: 1, to: startDate) ?? startDate.addingTimeInterval(3600)
        startDatePicker.date = startDate
        endDatePicker.date = endDate
        titleField.becomeFirstResponder()
    }

    private func makeSection(title: String, contentView: UIView) -> UIView {
        let containerView = UIView()
        containerView.backgroundColor = .systemBackground
        containerView.layer.cornerRadius = 22
        containerView.layer.cornerCurve = .continuous

        let titleLabel = UILabel()
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.adjustsFontForContentSizeCategory = true
        titleLabel.text = title

        contentView.translatesAutoresizingMaskIntoConstraints = false

        containerView.addSubview(titleLabel)
        containerView.addSubview(contentView)

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: containerView.topAnchor, constant: 18),
            titleLabel.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            titleLabel.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),

            contentView.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 12),
            contentView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor, constant: 16),
            contentView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor, constant: -16),
            contentView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor, constant: -16),
        ])

        return containerView
    }

    @objc
    private func closeTapped() {
        dismiss(animated: true)
    }

    @objc
    private func saveTapped() {
        let trimmedTitle = titleField.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let trimmedDescription = descriptionTextView.textColor == .placeholderText
            ? ""
            : descriptionTextView.text.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !trimmedTitle.isEmpty else {
            showAlert(message: "Добавь название дела, чтобы его можно было сохранить.")
            return
        }

        guard endDatePicker.date > startDatePicker.date else {
            showAlert(message: "Время окончания должно быть позже времени начала.")
            return
        }

        let task = TodoItem(
            id: UUID().uuidString,
            startDate: startDatePicker.date,
            endDate: endDatePicker.date,
            name: trimmedTitle,
            description: trimmedDescription.isEmpty ? "Описание не указано." : trimmedDescription
        )

        delegate?.createTaskViewController(self, didCreate: task)
        dismiss(animated: true)
    }

    private func showAlert(message: String) {
        let alert = UIAlertController(title: "Проверь данные", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Ок", style: .default))
        present(alert, animated: true)
    }
}

extension CreateTaskViewController: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        if textView.textColor == .placeholderText {
            textView.text = nil
            textView.textColor = .label
        }
    }

    func textViewDidEndEditing(_ textView: UITextView) {
        if textView.text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            textView.text = "Краткое описание"
            textView.textColor = .placeholderText
        }
    }
}
