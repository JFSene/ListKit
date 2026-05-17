import UIKit

final class AddGoalViewController: UIViewController {
    private let existingItem: GoalItem?
    private let onSave: (String) -> Void
    private let titleField = UITextField()

    init(item: GoalItem? = nil, onSave: @escaping (String) -> Void) {
        self.existingItem = item
        self.onSave = onSave
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = existingItem == nil ? L10n.Goal.newMilestone : L10n.Goal.editMilestone
        view.backgroundColor = AppColors.background
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(cancelTapped))
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .save, target: self, action: #selector(saveTapped))
        titleField.placeholder = L10n.Goal.milestonePlaceholder
        titleField.borderStyle = .roundedRect
        titleField.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(titleField)
        NSLayoutConstraint.activate([
            titleField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            titleField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            titleField.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24)
        ])
        titleField.text = existingItem?.title
    }

    @objc private func cancelTapped() { dismiss(animated: true) }

    @objc private func saveTapped() {
        guard let text = titleField.text?.trimmed, text.isNotEmpty else { return }
        onSave(text)
        dismiss(animated: true)
    }
}
