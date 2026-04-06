import UIKit

final class CalendarDayCell: UICollectionViewCell {
    static let reuseIdentifier = "CalendarDayCell"

    private let dayLabel = UILabel()
    private let dotView = UIView()
    private var defaultTextColor: UIColor = .label

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureView()
        configureHierarchy()
        configureLayout()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(dayNumber: String, isSelected: Bool, isCurrentMonth: Bool, isToday: Bool, hasTasks: Bool) {
        dayLabel.text = dayNumber
        defaultTextColor = isCurrentMonth ? .label : .tertiaryLabel
        dayLabel.textColor = defaultTextColor
        dotView.isHidden = !hasTasks
        contentView.layer.borderWidth = isToday && !isSelected ? 1 : 0
        contentView.layer.borderColor = UIColor.systemBlue.withAlphaComponent(0.4).cgColor
        updateSelectionAppearance(isSelected: isSelected)
    }

    private func configureView() {
        contentView.layer.cornerRadius = 14
        contentView.layer.cornerCurve = .continuous
        contentView.backgroundColor = .systemBackground
    }

    private func configureHierarchy() {
        dayLabel.translatesAutoresizingMaskIntoConstraints = false
        dayLabel.font = .preferredFont(forTextStyle: .body)
        dayLabel.adjustsFontForContentSizeCategory = true
        dayLabel.textAlignment = .center

        dotView.translatesAutoresizingMaskIntoConstraints = false
        dotView.backgroundColor = .systemBlue
        dotView.layer.cornerRadius = 3

        contentView.addSubview(dayLabel)
        contentView.addSubview(dotView)
    }

    private func configureLayout() {
        NSLayoutConstraint.activate([
            dayLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            dayLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor, constant: -4),

            dotView.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            dotView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            dotView.widthAnchor.constraint(equalToConstant: 6),
            dotView.heightAnchor.constraint(equalToConstant: 6),
        ])
    }

    override func prepareForReuse() {
        super.prepareForReuse()
        contentView.backgroundColor = .systemBackground
        dayLabel.textColor = .label
        dotView.backgroundColor = .systemBlue
        contentView.layer.borderWidth = 0
    }

    private func updateSelectionAppearance(isSelected: Bool) {
        if isSelected {
            contentView.backgroundColor = .systemBlue
            dayLabel.textColor = .white
            dotView.backgroundColor = .white
        } else {
            contentView.backgroundColor = .systemBackground
            dayLabel.textColor = defaultTextColor
            dotView.backgroundColor = .systemBlue
        }
    }
}
