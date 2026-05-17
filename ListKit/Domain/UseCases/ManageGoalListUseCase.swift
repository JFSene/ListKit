import Combine
import Foundation

final class ManageGoalListUseCase: ManageGoalListUseCaseProtocol {
    private let repository: ListRepositoryProtocol

    init(repository: ListRepositoryProtocol) {
        self.repository = repository
    }

    func createList(name: String) -> AnyPublisher<GoalListModel, Error> {
        repository.saveGoalList(GoalListModel(name: name))
    }

    func saveList(_ list: GoalListModel) -> AnyPublisher<GoalListModel, Error> {
        repository.saveGoalList(list)
    }

    func addItem(_ item: GoalItem, to list: GoalListModel) -> AnyPublisher<GoalListModel, Error> {
        var updated = list
        var newItem = item
        let maxIndex = list.items.map(\.sortIndex).max() ?? -1
        newItem.sortIndex = maxIndex + 1
        updated.items.append(newItem)
        return repository.saveGoalList(updated)
    }

    func updateItem(_ item: GoalItem, in list: GoalListModel) -> AnyPublisher<GoalListModel, Error> {
        var updated = list
        guard let index = updated.items.firstIndex(where: { $0.id == item.id }) else {
            return Just(list).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
        updated.items[index] = item
        return repository.saveGoalList(updated)
    }

    func deleteItem(id: UUID, from list: GoalListModel) -> AnyPublisher<GoalListModel, Error> {
        var updated = list
        updated.items.removeAll { $0.id == id }
        return repository.saveGoalList(updated)
    }

    func toggleItem(_ item: GoalItem, in list: GoalListModel) -> AnyPublisher<GoalListModel, Error> {
        var updated = list
        guard let index = updated.items.firstIndex(where: { $0.id == item.id }) else {
            return Just(list).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
        var toggled = updated.items[index]
        toggled.isCompleted.toggle()
        toggled.completedAt = toggled.isCompleted ? Date() : nil
        updated.items[index] = toggled
        return repository.saveGoalList(updated)
    }
}
