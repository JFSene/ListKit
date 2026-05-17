import UIKit

final class GoalItemCell: UITableViewCell {
    static let reuseIdentifier = "GoalItemCell"

    private let checkButton = UIButton(type: .system)
    private let titleLabel = UILabel()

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

    func configure(with item: GoalItem) {
        titleLabel.text = item.title
        let image = item.isCompleted ? AppIcons.checkOn : AppIcons.checkOff
        checkButton.setImage(image, for: .normal)
        checkButton.tintColor = item.isCompleted ? AppColors.primary : AppColors.secondaryText
        titleLabel.textColor = item.isCompleted ? AppColors.checkedDimmed : AppColors.primaryText
        alpha = item.isCompleted ? 0.75 : 1
    }

    private func setup() {
        checkButton.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.font = AppTypography.body()
        checkButton.addTarget(self, action: #selector(toggleTapped), for: .touchUpInside)
        contentView.addSubview(checkButton)
        contentView.addSubview(titleLabel)
        NSLayoutConstraint.activate([
            checkButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            checkButton.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            checkButton.widthAnchor.constraint(equalToConstant: 28),
            checkButton.heightAnchor.constraint(equalToConstant: 28),
            titleLabel.leadingAnchor.constraint(equalTo: checkButton.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 14),
            titleLabel.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -14)
        ])
    }

    @objc private func toggleTapped() {
        onToggle?()
    }
}
