import Foundation

struct AppDependencies {
    let repository: ListRepositoryProtocol
    let sortItemsUseCase: SortItemsUseCaseProtocol
    let toggleItemUseCase: ToggleItemUseCaseProtocol
    let resetListUseCase: ResetListUseCaseProtocol
    let manageShoppingListUseCase: ManageShoppingListUseCaseProtocol
    let manageTaskListUseCase: ManageTaskListUseCaseProtocol
    let manageGoalListUseCase: ManageGoalListUseCaseProtocol
    let sortTaskItemsUseCase: SortTaskItemsUseCaseProtocol
    let sortGoalItemsUseCase: SortGoalItemsUseCaseProtocol

    static func live() -> AppDependencies {
        let stack = CoreDataStack()
        let repository = CoreDataListRepository(stack: stack)
        return AppDependencies(repository: repository)
    }

    static func mock(repository: MockListRepository = MockListRepository()) -> AppDependencies {
        AppDependencies(repository: repository)
    }

    init(repository: ListRepositoryProtocol) {
        self.repository = repository
        self.sortItemsUseCase = SortItemsUseCase()
        self.toggleItemUseCase = ToggleItemUseCase(repository: repository)
        self.resetListUseCase = ResetListUseCase(repository: repository)
        self.manageShoppingListUseCase = ManageShoppingListUseCase(repository: repository)
        self.manageTaskListUseCase = ManageTaskListUseCase(repository: repository)
        self.manageGoalListUseCase = ManageGoalListUseCase(repository: repository)
        self.sortTaskItemsUseCase = SortTaskItemsUseCase()
        self.sortGoalItemsUseCase = SortGoalItemsUseCase()
    }
}
