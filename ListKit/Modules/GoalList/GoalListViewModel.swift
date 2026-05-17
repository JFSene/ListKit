import Combine
import Foundation

final class GoalListViewModel {
    @Published private(set) var displayedItems: [GoalItem] = []
    @Published private(set) var listName: String = ""
    @Published private(set) var progress: Double = 0
    @Published private(set) var progressLabel: String = "0%"
    @Published private(set) var errorMessage: String?

    private let manageUseCase: ManageGoalListUseCaseProtocol
    private let sortUseCase: SortGoalItemsUseCaseProtocol
    private var cancellables = Set<AnyCancellable>()
    private var list: GoalListModel

    init(
        list: GoalListModel,
        manageUseCase: ManageGoalListUseCaseProtocol,
        sortUseCase: SortGoalItemsUseCaseProtocol
    ) {
        self.list = list
        self.listName = list.name
        self.manageUseCase = manageUseCase
        self.sortUseCase = sortUseCase
        refreshDisplayedItems()
    }

    func toggleItem(_ item: GoalItem) {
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

    func addItem(title: String) {
        let item = GoalItem(title: title.trimmed)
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

    func updateItem(_ item: GoalItem) {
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

    func item(for id: UUID) -> GoalItem? {
        list.items.first { $0.id == id }
    }

    private func apply(_ updated: GoalListModel) {
        list = updated
        listName = updated.name
        progress = updated.progress
        progressLabel = updated.progressLabel
        refreshDisplayedItems()
    }

    private func refreshDisplayedItems() {
        displayedItems = sortUseCase.sortedItems(from: list.items)
        progress = list.progress
        progressLabel = list.progressLabel
    }
}
