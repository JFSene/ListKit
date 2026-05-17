import Foundation

final class SortItemsUseCase: SortItemsUseCaseProtocol {
    func sortedItems(from items: [ShoppingItem], mode: SortMode) -> [ShoppingItem] {
        let unchecked = items
            .filter { !$0.isChecked }
            .sorted(by: sortComparator(for: mode))

        let checked = items
            .filter { $0.isChecked }
            .sorted { ($0.checkedAt ?? .distantPast) > ($1.checkedAt ?? .distantPast) }

        return unchecked + checked
    }

    private func sortComparator(for mode: SortMode) -> (ShoppingItem, ShoppingItem) -> Bool {
        switch mode {
        case .category:
            return { lhs, rhs in
                if lhs.category.rawValue == rhs.category.rawValue {
                    return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
                }
                return lhs.category.rawValue < rhs.category.rawValue
            }
        case .alphabetical:
            return { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        case .manual:
            return { $0.sortIndex < $1.sortIndex }
        }
    }
}
