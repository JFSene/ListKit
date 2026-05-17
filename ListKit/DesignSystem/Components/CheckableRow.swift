import UIKit

final class CheckableRow: UIView {
    let checkButton = UIButton(type: .system)
    let titleLabel = UILabel()
    let subtitleLabel = UILabel()
    let badge = UILabel()

    var onToggle: (() -> Void)?

    init() {
        super.init(frame: .zero)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(with item: ShoppingItem) {
        titleLabel.text = item.name
        subtitleLabel.text = item.quantityLabel
        badge.text = item.category.displayName
        updateCheckedState(item.isChecked)
    }

    func updateCheckedState(_ isChecked: Bool) {
        let image = isChecked ? AppIcons.checkOn : AppIcons.checkOff
        checkButton.setImage(image, for: .normal)
        checkButton.tintColor = isChecked ? AppColors.primary : AppColors.secondaryText
        titleLabel.textColor = isChecked ? AppColors.checkedDimmed : AppColors.primaryText
        subtitleLabel.textColor = isChecked ? AppColors.checkedDimmed : AppColors.secondaryText
        alpha = isChecked ? 0.75 : 1
    }

    private func setup() {
        checkButton.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        badge.translatesAutoresizingMaskIntoConstraints = false

        titleLabel.font = AppTypography.body()
        subtitleLabel.font = AppTypography.caption()
        badge.font = AppTypography.caption()
        badge.textColor = AppColors.badgeText
        badge.backgroundColor = AppColors.badgeBackground
        badge.layer.cornerRadius = 8
        badge.clipsToBounds = true
        badge.textAlignment = .center

        checkButton.addTarget(self, action: #selector(toggleTapped), for: .touchUpInside)

        addSubview(checkButton)
        addSubview(titleLabel)
        addSubview(subtitleLabel)
        addSubview(badge)

        NSLayoutConstraint.activate([
            checkButton.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 16),
            checkButton.centerYAnchor.constraint(equalTo: centerYAnchor),
            checkButton.widthAnchor.constraint(equalToConstant: 28),
            checkButton.heightAnchor.constraint(equalToConstant: 28),

            titleLabel.leadingAnchor.constraint(equalTo: checkButton.trailingAnchor, constant: 12),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -16),
            titleLabel.topAnchor.constraint(equalTo: topAnchor, constant: 12),

            subtitleLabel.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),

            badge.leadingAnchor.constraint(equalTo: titleLabel.leadingAnchor),
            badge.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 6),
            badge.bottomAnchor.constraint(equalTo: bottomAnchor, constant: -12),
            badge.heightAnchor.constraint(equalToConstant: 24)
        ])
    }

    @objc private func toggleTapped() {
        onToggle?()
    }
}
