import Combine
import Foundation

protocol ListRepositoryProtocol {
    func fetchAllLists() -> AnyPublisher<[HomeListItem], Error>
    func fetchShoppingLists() -> AnyPublisher<[ShoppingListModel], Error>
    func fetchShoppingList(id: UUID) -> AnyPublisher<ShoppingListModel?, Error>
    func saveShoppingList(_ list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error>
    func fetchTaskLists() -> AnyPublisher<[TaskListModel], Error>
    func fetchTaskList(id: UUID) -> AnyPublisher<TaskListModel?, Error>
    func saveTaskList(_ list: TaskListModel) -> AnyPublisher<TaskListModel, Error>
    func fetchGoalLists() -> AnyPublisher<[GoalListModel], Error>
    func fetchGoalList(id: UUID) -> AnyPublisher<GoalListModel?, Error>
    func saveGoalList(_ list: GoalListModel) -> AnyPublisher<GoalListModel, Error>
    func deleteList(id: UUID) -> AnyPublisher<Void, Error>
}
