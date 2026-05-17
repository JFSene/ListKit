import UIKit

final class FAB: UIButton {
    var action: (() -> Void)?

    init() {
        super.init(frame: .zero)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        setImage(AppIcons.add, for: .normal)
        tintColor = .white
        backgroundColor = AppColors.primary
        layer.cornerRadius = 28
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.2
        layer.shadowRadius = 8
        layer.shadowOffset = CGSize(width: 0, height: 4)
        translatesAutoresizingMaskIntoConstraints = false
        addTarget(self, action: #selector(tapped), for: .touchUpInside)
        accessibilityLabel = L10n.Home.createListA11y
    }

    @objc private func tapped() {
        action?()
    }
}
