import UIKit

final class TaskItemCell: UITableViewCell {
    static let reuseIdentifier = "TaskItemCell"

    private let checkButton = UIButton(type: .system)
    private let titleLabel = UILabel()
    private let detailLabel = UILabel()
    private let priorityLabel = UILabel()

    var onToggle: (() -> Void)?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(with item: TaskItem) {
        titleLabel.text = item.title
        priorityLabel.text = item.priority.displayName
        if let due = item.dueDate {
            let formatter = DateFormatter()
            formatter.dateStyle = .short
            detailLabel.text = L10n.Task.dueOn(formatter.string(from: due))
        } else {
            detailLabel.text = L10n.Task.noDue
        }
        let image = item.isCompleted ? AppIcons.checkOn : AppIcons.checkOff
        checkButton.setImage(image, for: .normal)
        checkButton.tintColor = item.isCompleted ? AppColors.primary : AppColors.secondaryText
        titleLabel.textColor = item.isCompleted ? AppColors.checkedDimmed : AppColors.primaryText
        detailLabel.textColor = item.isCompleted ? AppColors.checkedDimmed : AppColors.secondaryText
        alpha = item.isCompleted ? 0.75 : 1
    }

    private func setup() {
        [checkButton, titleLabel, detailLabel, priorityLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            contentView.addSubview($0)
        }
        titleLabel.font = AppTypography.body()
        detailLabel.font = AppTypography.caption()
        priorityLabel.font = AppTypography.caption()
        priorityLabel.textColor = AppColors.badgeText
        priorityLabel.backgroundColor = AppColors.badgeBackground
        priorityLabel.layer.cornerRadius = 8
        priorityLabel.clipsToBounds = true
        priorityLabel.textAlignment = .center
        checkButton.addTarget(self, action: #selector(toggleTapped), for: .touchUpInside)

        NSLayoutConstraint.activate([
            checkButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            checkButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkButton.widthAnchor.constraint(equalToConstant: 28),
            checkButton.heightAnchor.constraint(equalToConstant: 28),
            titleLabel.leadingAnchor.constraint(equalTo: checkButton.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: priorityLabel.leadingAnchor, constant: -8),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 12),
            priorityLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            priorityLabel.centerYAnchor.constraint(equalTo: titleLabel.centerYAnchor),
            priorityLabel.widthAnchor.constraint(greaterThanOrEqualToConstant: 56),
            priorityLabel.heightAnchor.constraint(equalToConstant: 24),
            detailLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            detailLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            detailLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -12)
        ])
    }

    @objc private func toggleTapped() {
        onToggle?()
    }
}
