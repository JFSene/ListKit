import Combine
import UIKit

final class GoalListViewController: UIViewController {
    private enum Section { case main }
    private enum Item: Hashable { case row(UUID) }

    private let viewModel: GoalListViewModel
    private var cancellables = Set<AnyCancellable>()
    private let headerView = UIView()
    private let progressView = UIProgressView(progressViewStyle: .default)
    private let progressLabel = UILabel()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var dataSource: UITableViewDiffableDataSource<Section, Item>!

    var onAddItem: (() -> Void)?
    var onEditItem: ((GoalItem) -> Void)?

    init(viewModel: GoalListViewModel) {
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
        setupHeader()
        configureTableView()
        bind()
    }

    private func setupHeader() {
        headerView.backgroundColor = AppColors.card
        progressView.progressTintColor = AppColors.primary
        progressLabel.font = AppTypography.headline()
        progressLabel.textAlignment = .center
        [progressLabel, progressView].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            headerView.addSubview($0)
        }
        NSLayoutConstraint.activate([
            progressLabel.topAnchor.constraint(equalTo: headerView.topAnchor, constant: 16),
            progressLabel.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            progressLabel.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            progressView.topAnchor.constraint(equalTo: progressLabel.bottomAnchor, constant: 12),
            progressView.leadingAnchor.constraint(equalTo: headerView.leadingAnchor, constant: 16),
            progressView.trailingAnchor.constraint(equalTo: headerView.trailingAnchor, constant: -16),
            progressView.bottomAnchor.constraint(equalTo: headerView.bottomAnchor, constant: -16)
        ])
        headerView.frame = CGRect(x: 0, y: 0, width: view.bounds.width, height: 88)
        tableView.tableHeaderView = headerView
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard let header = tableView.tableHeaderView else { return }
        let size = header.systemLayoutSizeFitting(
            CGSize(width: tableView.bounds.width, height: UIView.layoutFittingCompressedSize.height),
            withHorizontalFittingPriority: .required,
            verticalFittingPriority: .fittingSizeLevel
        )
        if header.frame.height != size.height {
            header.frame.size.height = size.height
            tableView.tableHeaderView = header
        }
    }

    private func configureTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(GoalItemCell.self, forCellReuseIdentifier: GoalItemCell.reuseIdentifier)
        tableView.delegate = self
        view.addSubview(tableView)
        tableView.pinToEdges(of: view)

        dataSource = UITableViewDiffableDataSource(tableView: tableView) { [weak self] tableView, indexPath, item in
            guard let self, case let .row(id) = item, let goalItem = self.viewModel.item(for: id) else {
                return UITableViewCell()
            }
            let cell = tableView.dequeueReusableCell(withIdentifier: GoalItemCell.reuseIdentifier, for: indexPath) as! GoalItemCell
            cell.configure(with: goalItem)
            cell.onToggle = { [weak self] in self?.viewModel.toggleItem(goalItem) }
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

        Publishers.CombineLatest(viewModel.$progress, viewModel.$progressLabel)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] progress, label in
                self?.progressView.progress = Float(progress)
                self?.progressLabel.text = L10n.Goal.progress(label)
            }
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

    private func applySnapshot(_ items: [GoalItem]) {
        var snapshot = NSDiffableDataSourceSnapshot<Section, Item>()
        snapshot.appendSections([.main])
        snapshot.appendItems(items.map { .row($0.id) })
        dataSource.apply(snapshot, animatingDifferences: true)
    }

    @objc private func addTapped() { onAddItem?() }
}

extension GoalListViewController: UITableViewDelegate {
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
