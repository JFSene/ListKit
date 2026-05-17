import Combine
import Foundation

protocol ManageTaskListUseCaseProtocol {
    func createList(name: String) -> AnyPublisher<TaskListModel, Error>
    func saveList(_ list: TaskListModel) -> AnyPublisher<TaskListModel, Error>
    func addItem(_ item: TaskItem, to list: TaskListModel) -> AnyPublisher<TaskListModel, Error>
    func updateItem(_ item: TaskItem, in list: TaskListModel) -> AnyPublisher<TaskListModel, Error>
    func deleteItem(id: UUID, from list: TaskListModel) -> AnyPublisher<TaskListModel, Error>
    func toggleItem(_ item: TaskItem, in list: TaskListModel) -> AnyPublisher<TaskListModel, Error>
}

protocol ManageGoalListUseCaseProtocol {
    func createList(name: String) -> AnyPublisher<GoalListModel, Error>
    func saveList(_ list: GoalListModel) -> AnyPublisher<GoalListModel, Error>
    func addItem(_ item: GoalItem, to list: GoalListModel) -> AnyPublisher<GoalListModel, Error>
    func updateItem(_ item: GoalItem, in list: GoalListModel) -> AnyPublisher<GoalListModel, Error>
    func deleteItem(id: UUID, from list: GoalListModel) -> AnyPublisher<GoalListModel, Error>
    func toggleItem(_ item: GoalItem, in list: GoalListModel) -> AnyPublisher<GoalListModel, Error>
}

protocol SortTaskItemsUseCaseProtocol {
    func sortedItems(from items: [TaskItem]) -> [TaskItem]
}

protocol SortGoalItemsUseCaseProtocol {
    func sortedItems(from items: [GoalItem]) -> [GoalItem]
}
