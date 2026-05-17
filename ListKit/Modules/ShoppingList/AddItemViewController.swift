import UIKit

final class AddItemViewController: UIViewController {
    private let existingItem: ShoppingItem?
    private let onSave: (String, Double, MeasurementUnit, ItemCategory) -> Void

    private let nameField = UITextField()
    private let quantityField = UITextField()
    private let unitPicker = UIPickerView()
    private let categoryPicker = UIPickerView()
    private var selectedUnit: MeasurementUnit = .units
    private var selectedCategory: ItemCategory = .other

    init(
        item: ShoppingItem? = nil,
        onSave: @escaping (String, Double, MeasurementUnit, ItemCategory) -> Void
    ) {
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
        title = existingItem == nil ? L10n.Shopping.newItem : L10n.Shopping.editItem
        view.backgroundColor = AppColors.background
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancelTapped)
        )
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .save,
            target: self,
            action: #selector(saveTapped)
        )
        setupForm()
        if let item = existingItem {
            nameField.text = item.name
            quantityField.text = String(item.quantity)
            selectedUnit = item.unit
            selectedCategory = item.category
            unitPicker.selectRow(MeasurementUnit.allCases.firstIndex(of: item.unit) ?? 0, inComponent: 0, animated: false)
            categoryPicker.selectRow(ItemCategory.allCases.firstIndex(of: item.category) ?? 0, inComponent: 0, animated: false)
        }
    }

    private func setupForm() {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        configureField(nameField, placeholder: L10n.Shopping.itemName)
        configureField(quantityField, placeholder: L10n.Common.quantity)
        quantityField.keyboardType = .decimalPad

        unitPicker.dataSource = self
        unitPicker.delegate = self
        categoryPicker.dataSource = self
        categoryPicker.delegate = self

        stack.addArrangedSubview(labeled(L10n.Common.name, nameField))
        stack.addArrangedSubview(labeled(L10n.Common.quantity, quantityField))
        stack.addArrangedSubview(labeled(L10n.Common.unit, unitPicker))
        stack.addArrangedSubview(labeled(L10n.Common.category, categoryPicker))

        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 24),
            unitPicker.heightAnchor.constraint(equalToConstant: 120),
            categoryPicker.heightAnchor.constraint(equalToConstant: 120)
        ])
    }

    private func configureField(_ field: UITextField, placeholder: String) {
        field.placeholder = placeholder
        field.borderStyle = .roundedRect
        field.font = AppTypography.body()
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

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }

    @objc private func saveTapped() {
        guard let name = nameField.text?.trimmed, name.isNotEmpty else { return }
        let quantity = Double(quantityField.text?.replacingOccurrences(of: ",", with: ".") ?? "1") ?? 1
        onSave(name, quantity, selectedUnit, selectedCategory)
        dismiss(animated: true)
    }
}

extension AddItemViewController: UIPickerViewDataSource, UIPickerViewDelegate {
    func numberOfComponents(in pickerView: UIPickerView) -> Int { 1 }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        pickerView === unitPicker ? MeasurementUnit.allCases.count : ItemCategory.allCases.count
    }

    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        if pickerView === unitPicker {
            return MeasurementUnit.allCases[row].rawValue
        }
        return ItemCategory.allCases[row].displayName
    }

    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        if pickerView === unitPicker {
            selectedUnit = MeasurementUnit.allCases[row]
        } else {
            selectedCategory = ItemCategory.allCases[row]
        }
    }
}
