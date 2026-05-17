import Combine
import Foundation

final class TaskListViewModel {
    @Published private(set) var displayedItems: [TaskItem] = []
    @Published private(set) var listName: String = ""
    @Published private(set) var errorMessage: String?

    private let manageUseCase: ManageTaskListUseCaseProtocol
    private let sortUseCase: SortTaskItemsUseCaseProtocol
    private var cancellables = Set<AnyCancellable>()
    private var list: TaskListModel

    init(
        list: TaskListModel,
        manageUseCase: ManageTaskListUseCaseProtocol,
        sortUseCase: SortTaskItemsUseCaseProtocol
    ) {
        self.list = list
        self.listName = list.name
        self.manageUseCase = manageUseCase
        self.sortUseCase = sortUseCase
        refreshDisplayedItems()
    }

    func toggleItem(_ item: TaskItem) {
        manageUseCase.toggleItem(item, in: list)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] updated in
                self?.apply(updated)
            }
            .store(in: &cancellables)
    }

    func addItem(title: String, priority: TaskPriority, dueDate: Date?) {
        let item = TaskItem(title: title.trimmed, priority: priority, dueDate: dueDate)
        manageUseCase.addItem(item, to: list)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] updated in
                self?.apply(updated)
            }
            .store(in: &cancellables)
    }

    func updateItem(_ item: TaskItem) {
        manageUseCase.updateItem(item, in: list)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] updated in
                self?.apply(updated)
            }
            .store(in: &cancellables)
    }

    func deleteItem(id: UUID) {
        manageUseCase.deleteItem(id: id, from: list)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] updated in
                self?.apply(updated)
            }
            .store(in: &cancellables)
    }

    func item(for id: UUID) -> TaskItem? {
        list.items.first { $0.id == id }
    }

    private func apply(_ updated: TaskListModel) {
        list = updated
        listName = updated.name
        refreshDisplayedItems()
    }

    private func refreshDisplayedItems() {
        displayedItems = sortUseCase.sortedItems(from: list.items)
    }
}
