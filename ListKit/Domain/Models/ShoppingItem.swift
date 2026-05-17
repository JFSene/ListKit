import Foundation

struct ShoppingItem: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var quantity: Double
    var unit: MeasurementUnit
    var category: ItemCategory
    var isChecked: Bool
    var checkedAt: Date?
    var sortIndex: Int

    init(
        id: UUID = UUID(),
        name: String,
        quantity: Double = 1,
        unit: MeasurementUnit = .units,
        category: ItemCategory = .other,
        isChecked: Bool = false,
        checkedAt: Date? = nil,
        sortIndex: Int = 0
    ) {
        self.id = id
        self.name = name
        self.quantity = quantity
        self.unit = unit
        self.category = category
        self.isChecked = isChecked
        self.checkedAt = checkedAt
        self.sortIndex = sortIndex
    }
}

enum MeasurementUnit: String, Codable, CaseIterable {
    case units = "un"
    case kilograms = "kg"
    case grams = "g"
    case liters = "L"
    case milliliters = "mL"
    case boxes = "cx"
    case packages = "pct"
}

enum ItemCategory: String, Codable, CaseIterable {
    case produce
    case dairy
    case meat
    case bakery
    case frozen
    case cleaning
    case hygiene
    case beverages
    case other

    var displayName: String {
        L10n.Category.name(rawValue)
    }

    /// Maps legacy Portuguese values persisted before localization migration.
    static func fromStored(_ raw: String) -> ItemCategory? {
        if let category = ItemCategory(rawValue: raw) { return category }
        switch raw {
        case "Hortifruti": return .produce
        case "Laticínios": return .dairy
        case "Carnes": return .meat
        case "Padaria": return .bakery
        case "Congelados": return .frozen
        case "Limpeza": return .cleaning
        case "Higiene": return .hygiene
        case "Bebidas": return .beverages
        case "Outros": return .other
        default: return nil
        }
    }
}

extension ShoppingItem {
    var quantityLabel: String {
        let formatted = quantity.truncatingRemainder(dividingBy: 1) == 0
            ? String(format: "%.0f", quantity)
            : String(format: "%.1f", quantity)
        return "\(formatted) \(unit.rawValue)"
    }

    static func mock(
        name: String = "Leite",
        category: ItemCategory = .dairy,
        sortIndex: Int = 0
    ) -> ShoppingItem {
        ShoppingItem(name: name, quantity: 2, unit: .liters, category: category, sortIndex: sortIndex)
    }
}
