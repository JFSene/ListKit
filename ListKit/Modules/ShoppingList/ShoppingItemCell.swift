import UIKit

final class ShoppingItemCell: UITableViewCell {
    static let reuseIdentifier = "ShoppingItemCell"

    private let row = CheckableRow()

    var onToggle: (() -> Void)?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        selectionStyle = .none
        row.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(row)
        row.pinToEdges(of: contentView)
        row.onToggle = { [weak self] in self?.onToggle?() }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func configure(with item: ShoppingItem) {
        row.configure(with: item)
    }
}
