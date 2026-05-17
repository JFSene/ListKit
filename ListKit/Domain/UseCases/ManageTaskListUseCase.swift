import Combine
import Foundation

final class ManageTaskListUseCase: ManageTaskListUseCaseProtocol {
    private let repository: ListRepositoryProtocol

    init(repository: ListRepositoryProtocol) {
        self.repository = repository
    }

    func createList(name: String) -> AnyPublisher<TaskListModel, Error> {
        repository.saveTaskList(TaskListModel(name: name))
    }

    func saveList(_ list: TaskListModel) -> AnyPublisher<TaskListModel, Error> {
        repository.saveTaskList(list)
    }

    func addItem(_ item: TaskItem, to list: TaskListModel) -> AnyPublisher<TaskListModel, Error> {
        var updated = list
        var newItem = item
        let maxIndex = list.items.map(\.sortIndex).max() ?? -1
        newItem.sortIndex = maxIndex + 1
        updated.items.append(newItem)
        return repository.saveTaskList(updated)
    }

    func updateItem(_ item: TaskItem, in list: TaskListModel) -> AnyPublisher<TaskListModel, Error> {
        var updated = list
        guard let index = updated.items.firstIndex(where: { $0.id == item.id }) else {
            return Just(list).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
        updated.items[index] = item
        return repository.saveTaskList(updated)
    }

    func deleteItem(id: UUID, from list: TaskListModel) -> AnyPublisher<TaskListModel, Error> {
        var updated = list
        updated.items.removeAll { $0.id == id }
        return repository.saveTaskList(updated)
    }

    func toggleItem(_ item: TaskItem, in list: TaskListModel) -> AnyPublisher<TaskListModel, Error> {
        var updated = list
        guard let index = updated.items.firstIndex(where: { $0.id == item.id }) else {
            return Just(list).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
        var toggled = updated.items[index]
        toggled.isCompleted.toggle()
        toggled.completedAt = toggled.isCompleted ? Date() : nil
        updated.items[index] = toggled
        return repository.saveTaskList(updated)
    }
}
