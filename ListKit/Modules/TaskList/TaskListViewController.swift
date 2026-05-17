import Combine
import UIKit

final class TaskListViewController: UIViewController {
    private enum Section { case main }
    private enum Item: Hashable { case row(UUID) }

    private let viewModel: TaskListViewModel
    private var cancellables = Set<AnyCancellable>()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var dataSource: UITableViewDiffableDataSource<Section, Item>!

    var onAddItem: (() -> Void)?
    var onEditItem: ((TaskItem) -> Void)?

    init(viewModel: TaskListViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = AppColors.background
        navigationItem.rightBarButtonItem = UIBarButtonItem(image: AppIcons.add, style: .plain, target: self, action: #selector(addTapped))
        configureTableView()
        bind()
    }

    private func configureTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(TaskItemCell.self, forCellReuseIdentifier: TaskItemCell.reuseIdentifier)
        tableView.delegate = self
        view.addSubview(tableView)
        tableView.pinToEdges(of: view)

        dataSource = UITableViewDiffableDataSource(tableView: tableView) { [weak self] tableView, indexPath, item in
            guard let self, case let .row(id) = item, let task = self.viewModel.item(for: id) else {
                return UITableViewCell()
            }
            let cell = tableView.dequeueReusableCell(withIdentifier: TaskItemCell.reuseIdentifier, for: indexPath) as! TaskItemCell
            cell.configure(with: task)
            cell.onToggle = { [weak self] in self?.viewModel.toggleItem(task) }
            return cell
        }
    }

    private func bind() {
        viewModel.$displayedItems
            .receive(on: DispatchQueue.main)
            .sink { [weak self] items in self?.applySnapshot(items) }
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

    private func applySnapshot(_ items: [TaskItem]) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, Item>()
        snapshot.appendSections([.main])
        snapshot.appendItems(items.map { .row($0.id) })
        dataSource.apply(snapshot, animatingDifferences: true)
    }

    @objc private func addTapped() { onAddItem?() }
}

extension TaskListViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        guard let itemID = dataSource.itemIdentifier(for: indexPath),
              case let .row(id) = itemID,
              let item = viewModel.item(for: id) else { return }
        onEditItem?(item)
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        guard let itemID = dataSource.itemIdentifier(for: indexPath),
              case let .row(id) = itemID else { return nil }
        let delete = UIContextualAction(style: .destructive, title: L10n.Common.delete) { [weak self] _, _, completion in
            self?.viewModel.deleteItem(id: id)
            completion(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}
