import UIKit

final class ListTypePickerViewController: UIViewController {
    private let viewModel: ListTypePickerViewModel
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)

    var onSelectType: ((ListType) -> Void)?

    init(viewModel: ListTypePickerViewModel) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = L10n.ListPicker.newList
        view.backgroundColor = AppColors.background
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        view.addSubview(tableView)
        tableView.pinToEdges(of: view)
    }
}

extension ListTypePickerViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        viewModel.options.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let option = viewModel.options[indexPath.row]
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        var config = cell.defaultContentConfiguration()
        config.text = option.title
        config.secondaryText = option.subtitle
        switch option.type {
        case .shopping: config.image = AppIcons.shopping
        case .task: config.image = AppIcons.task
        case .goal: config.image = AppIcons.goal
        }
        cell.contentConfiguration = config
        cell.selectionStyle = .default
        cell.isUserInteractionEnabled = true
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let option = viewModel.options[indexPath.row]
        guard option.isEnabled else { return }
        dismiss(animated: true) { [weak self] in
            self?.onSelectType?(option.type)
        }
    }
}
