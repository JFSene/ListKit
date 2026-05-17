import UIKit

final class CategoryBadge: UILabel {
    init(category: ItemCategory) {
        super.init(frame: .zero)
        text = category.displayName
        font = AppTypography.caption()
        textColor = AppColors.badgeText
        backgroundColor = AppColors.badgeBackground
        layer.cornerRadius = 8
        clipsToBounds = true
        textAlignment = .center
        translatesAutoresizingMaskIntoConstraints = false
        layoutMargins = UIEdgeInsets(top: 4, left: 8, bottom: 4, right: 8)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override var intrinsicContentSize: CGSize {
        let size = super.intrinsicContentSize
        return CGSize(width: size.width + 16, height: size.height + 8)
    }
}
