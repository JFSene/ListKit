import Foundation

final class SortGoalItemsUseCase: SortGoalItemsUseCaseProtocol {
    func sortedItems(from items: [GoalItem]) -> [GoalItem] {
        let pending = items
            .filter { !$0.isCompleted }
            .sorted { $0.sortIndex < $1.sortIndex }

        let completed = items
            .filter(\.isCompleted)
            .sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }

        return pending + completed
    }
}
