import UIKit

final class AddTaskViewController: UIViewController {
    private let existingItem: TaskItem?
    private let onSave: (String, TaskPriority, Date?) -> Void

    private let titleField = UITextField()
    private let priorityPicker = UIPickerView()
    private let dueDateSwitch = UISwitch()
    private let dueDatePicker = UIDatePicker()
    private var selectedPriority: TaskPriority = .medium

    init(item: TaskItem? = nil, onSave: @escaping (String, TaskPriority, Date?) -> Void) {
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
        title = existingItem == nil ? L10n.Task.newItem : L10n.Task.editItem
        view.backgroundColor = AppColors.background
        navigationItem.leftBarButtonItem = UIBarButtonItem(barButtonSystemItem: .cancel, target: self, action: #selector(cancelTapped))
        navigationItem.rightBarButtonItem = UIBarButtonItem(barButtonSystemItem: .save, target: self, action: #selector(saveTapped))
        setupForm()
        if let item = existingItem {
            titleField.text = item.title
            selectedPriority = item.priority
            priorityPicker.selectRow(TaskPriority.allCases.firstIndex(of: item.priority) ?? 1, inComponent: 0, animated: false)
            if let due = item.dueDate {
                dueDateSwitch.isOn = true
                dueDatePicker.date = due
            }
        }
        updateDueDateVisibility()
    }

    private func setupForm() {
        titleField.placeholder = L10n.Task.titleField
        titleField.borderStyle = .roundedRect
        dueDatePicker.datePickerMode = .date
        dueDatePicker.preferredDatePickerStyle = .compact
        dueDatePicker.minimumDate = Date()
        priorityPicker.dataSource = self
        priorityPicker.delegate = self
        dueDateSwitch.addTarget(self, action: #selector(dueSwitchChanged), for: .valueChanged)

        let stack = UIStackView(arrangedSubviews: [
            labeled(L10n.Task.titleField, titleField),
            labeled(L10n.Task.priority, priorityPicker),
            switchRow(L10n.Task.dueDateToggle, dueDateSwitch),
            dueDatePicker
        ])
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            priorityPicker.heightAnchor.constraint(equalToConstant: 120)
        ])
    }

    private func labeled(_ title: String, _ view: UIView) -> UIStackView {
        let label = UILabel()
        label.text = title
        label.font = AppTypography.headline()
        let stack = UIStackView(arrangedSubviews: [label, view])
        stack.axis = .vertical
        stack.spacing = 8
        return stack
    }

    private func switchRow(_ title: String, _ toggle: UISwitch) -> UIStackView {
        let label = UILabel()
        label.text = title
        label.font = AppTypography.body()
        let stack = UIStackView(arrangedSubviews: [label, toggle])
        stack.axis = .horizontal
        stack.distribution = .equalSpacing
        return stack
    }

    @objc private func dueSwitchChanged() {
        updateDueDateVisibility()
    }

    private func updateDueDateVisibility() {
        dueDatePicker.isHidden = !dueDateSwitch.isOn
    }

    @objc private func cancelTapped() { dismiss(animated: true) }

    @objc private func saveTapped() {
        guard let text = titleField.text?.trimmed, text.isNotEmpty else { return }
        let due = dueDateSwitch.isOn ? dueDatePicker.date : nil
        onSave(text, selectedPriority, due)
        dismiss(animated: true)
    }
}

extension AddTaskViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }
    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        TaskPriority.allCases.count
    }
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        TaskPriority.allCases[row].displayName
    }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        selectedPriority = TaskPriority.allCases[row]
    }
}
