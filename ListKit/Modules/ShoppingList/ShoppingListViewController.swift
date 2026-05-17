import Combine
import UIKit

final class ShoppingListViewController: UIViewController {
    private enum Section { case main }
    private enum Item: Hashable { case row(UUID) }

    private let viewModel: ShoppingListViewModel
    private var cancellables = Set<AnyCancellable>()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var dataSource: UITableViewDiffableDataSource<Section, Item>!

    var onAddItem: (() -> Void)?
    var onEditItem: ((ShoppingItem) -> Void)?

    init(viewModel: ShoppingListViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = viewModel.listName
        view.backgroundColor = AppColors.background
        configureNavigation()
        configureTableView()
        bind()
    }

    private func configureNavigation() {
        navigationItem.rightBarButtonItems = [
            UIBarButtonItem(image: AppIcons.add, style: .plain, target: self, action: #selector(addTapped)),
            UIBarButtonItem(image: AppIcons.reset, style: .plain, target: self, action: #selector(resetTapped)),
            UIBarButtonItem(image: AppIcons.sort, menu: sortMenu())
        ]
    }

    private func sortMenu() -> UIMenu {
        UIMenu(children: SortMode.allCases.map { mode in
            UIAction(
                title: mode.displayName,
                state: viewModel.sortMode == mode ? .on : .off
            ) { [weak self] _ in
                self?.viewModel.changeSortMode(to: mode)
            }
        })
    }

    private func configureTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.separatorInset = UIEdgeInsets(top: 0, left: 56, bottom: 0, right: 0)
        tableView.register(ShoppingItemCell.self, forCellReuseIdentifier: ShoppingItemCell.reuseIdentifier)
        tableView.delegate = self
        tableView.dragDelegate = self
        tableView.dropDelegate = self
        tableView.dragInteractionEnabled = true
        view.addSubview(tableView)
        tableView.pinToEdges(of: view)

        dataSource = UITableViewDiffableDataSource(tableView: tableView) { [weak self] tableView, indexPath, item in
            guard let self,
                  case let .row(id) = item,
                  let shoppingItem = self.viewModel.item(for: id)
            else { return UITableViewCell() }

            let cell = tableView.dequeueReusableCell(
                withIdentifier: ShoppingItemCell.reuseIdentifier,
                for: indexPath
            ) as! ShoppingItemCell
            cell.configure(with: shoppingItem)
            cell.onToggle = { [weak self] in
                self?.viewModel.toggleItem(shoppingItem)
            }
            return cell
        }
    }

    private func bind() {
        viewModel.$displayedItems
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in
                self?.applySnapshot(items)
                self?.navigationItem.rightBarButtonItems?[2] = UIBarButtonItem(
                    image: AppIcons.sort,
                    menu: self?.sortMenu()
                )
            }
            .store(in: &cancellables)

        viewModel.$listName
            .receive(on: DispatchQueue.main)
            .sink { [weak self] name in self?.title = name }
            .store(in: &cancellables)

        viewModel.$errorMessage
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] message in
                let alert = UIAlertController(title: L10n.Common.error, message: message, preferredStyle: .alert)
                alert.addAction(UIAlertAction(title: L10n.Common.ok, style: .default))
                self?.present(alert, animated: true)
            }
            .store(in: &cancellables)
    }

    private func applySnapshot(_ items: [ShoppingItem]) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, Item>()
        snapshot.appendSections([.main])
        snapshot.appendItems(items.map { .row($0.id) })
        dataSource.apply(snapshot, animatingDifferences: true)
    }

    @objc private func addTapped() {
        onAddItem?()
    }

    @objc private func resetTapped() {
        let alert = UIAlertController(
            title: L10n.Shopping.resetTitle,
            message: L10n.Shopping.resetMessage,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: L10n.Common.cancel, style: .cancel))
        alert.addAction(UIAlertAction(title: L10n.Shopping.resetConfirm, style: .destructive) { [weak self] _ in
            self?.viewModel.resetList()
        })
        present(alert, animated: true)
    }
}

extension ShoppingListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let itemID = dataSource.itemIdentifier(for: indexPath),
              case let .row(id) = itemID,
              let item = viewModel.item(for: id)
        else { return }
        onEditItem?(item)
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        guard let itemID = dataSource.itemIdentifier(for: indexPath),
              case let .row(id) = itemID
        else { return nil }
        let delete = UIContextualAction(style: .destructive, title: L10n.Common.delete) { [weak self] _, _, completion in
            self?.viewModel.deleteItem(id: id)
            completion(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}

extension ShoppingListViewController: UITableViewDragDelegate, UITableViewDropDelegate {
    func tableView(_ tableView: UITableView, itemsForBeginning session: UIDragSession, at indexPath: IndexPath) -> [UIDragItem] {
        guard viewModel.sortMode == .manual,
              let itemID = dataSource.itemIdentifier(for: indexPath),
              case let .row(id) = itemID,
              let item = viewModel.item(for: id),
              !item.isChecked
        else { return [] }
        return [UIDragItem(itemProvider: NSItemProvider(object: id.uuidString as NSString))]
    }

    func tableView(_ tableView: UITableView, dropSessionDidUpdate session: UIDropSession, withDestinationIndexPath destinationIndexPath: IndexPath?) -> UITableViewDropProposal {
        UITableViewDropProposal(operation: viewModel.sortMode == .manual ? .move : .cancel)
    }

    func tableView(_ tableView: UITableView, performDropWith coordinator: UITableViewDropCoordinator) {
        guard viewModel.sortMode == .manual,
              let destination = coordinator.destinationIndexPath,
              let item = coordinator.items.first,
              let source = item.sourceIndexPath
        else { return }

        viewModel.moveUncheckedItems(from: source.row, to: destination.row)
        coordinator.drop(item.dragItem, toRowAt: destination)
    }
}
