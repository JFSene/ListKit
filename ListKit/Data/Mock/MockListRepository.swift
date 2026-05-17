import Combine
import Foundation

final class MockListRepository: ListRepositoryProtocol {
    private var shoppingLists: [UUID: ShoppingListModel]
    private var taskLists: [UUID: TaskListModel]
    private var goalLists: [UUID: GoalListModel]
    private let queue = DispatchQueue(label: "mock.list.repository")

    init(
        shoppingLists: [ShoppingListModel] = [.mock()],
        taskLists: [TaskListModel] = [],
        goalLists: [GoalListModel] = []
    ) {
        self.shoppingLists = Dictionary(uniqueKeysWithValues: shoppingLists.map { ($0.id, $0) })
        self.taskLists = Dictionary(uniqueKeysWithValues: taskLists.map { ($0.id, $0) })
        self.goalLists = Dictionary(uniqueKeysWithValues: goalLists.map { ($0.id, $0) })
    }

    func fetchAllLists() -> AnyPublisher<[HomeListItem], Error> {
        queue.sync {
            Publishers.Zip3(fetchShoppingLists(), fetchTaskLists(), fetchGoalLists())
                .map { shopping, tasks, goals in
                    (shopping.map(HomeListItem.shopping) +
                     tasks.map(HomeListItem.task) +
                     goals.map(HomeListItem.goal))
                        .sorted { $0.createdAt > $1.createdAt }
                }
                .eraseToAnyPublisher()
        }
    }

    func fetchShoppingLists() -> AnyPublisher<[ShoppingListModel], Error> {
        queue.sync {
            Just(shoppingLists.values.sorted { $0.createdAt > $1.createdAt })
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }

    func fetchShoppingList(id: UUID) -> AnyPublisher<ShoppingListModel?, Error> {
        queue.sync {
            Just(shoppingLists[id]).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
    }

    func saveShoppingList(_ list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error> {
        queue.sync {
            shoppingLists[list.id] = list
            return Just(list).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
    }

    func fetchTaskLists() -> AnyPublisher<[TaskListModel], Error> {
        queue.sync {
            Just(taskLists.values.sorted { $0.createdAt > $1.createdAt })
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }

    func fetchTaskList(id: UUID) -> AnyPublisher<TaskListModel?, Error> {
        queue.sync {
            Just(taskLists[id]).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
    }

    func saveTaskList(_ list: TaskListModel) -> AnyPublisher<TaskListModel, Error> {
        queue.sync {
            taskLists[list.id] = list
            return Just(list).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
    }

    func fetchGoalLists() -> AnyPublisher<[GoalListModel], Error> {
        queue.sync {
            Just(goalLists.values.sorted { $0.createdAt > $1.createdAt })
                .setFailureType(to: Error.self)
                .eraseToAnyPublisher()
        }
    }

    func fetchGoalList(id: UUID) -> AnyPublisher<GoalListModel?, Error> {
        queue.sync {
            Just(goalLists[id]).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
    }

    func saveGoalList(_ list: GoalListModel) -> AnyPublisher<GoalListModel, Error> {
        queue.sync {
            goalLists[list.id] = list
            return Just(list).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
    }

    func deleteList(id: UUID) -> AnyPublisher<Void, Error> {
        queue.sync {
            shoppingLists.removeValue(forKey: id)
            taskLists.removeValue(forKey: id)
            goalLists.removeValue(forKey: id)
            return Just(()).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
    }
}
