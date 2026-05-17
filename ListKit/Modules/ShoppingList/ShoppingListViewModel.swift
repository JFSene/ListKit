import Combine
import Foundation

final class ShoppingListViewModel {
    @Published private(set) var displayedItems: [ShoppingItem] = []
    @Published private(set) var sortMode: SortMode = .category
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var listName: String

    private let toggleItemUseCase: ToggleItemUseCaseProtocol
    private let sortItemsUseCase: SortItemsUseCaseProtocol
    private let resetListUseCase: ResetListUseCaseProtocol
    private let manageUseCase: ManageShoppingListUseCaseProtocol
    private var cancellables = Set<AnyCancellable>()
    private var list: ShoppingListModel

    init(
        list: ShoppingListModel,
        toggleItemUseCase: ToggleItemUseCaseProtocol,
        sortItemsUseCase: SortItemsUseCaseProtocol,
        resetListUseCase: ResetListUseCaseProtocol,
        manageUseCase: ManageShoppingListUseCaseProtocol
    ) {
        self.list = list
        self.listName = list.name
        self.sortMode = list.sortMode
        self.toggleItemUseCase = toggleItemUseCase
        self.sortItemsUseCase = sortItemsUseCase
        self.resetListUseCase = resetListUseCase
        self.manageUseCase = manageUseCase
        refreshDisplayedItems()
    }

    func toggleItem(_ item: ShoppingItem) {
        toggleItemUseCase.toggle(item: item, in: list)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] updatedList in
                self?.apply(updatedList)
            }
            .store(in: &cancellables)
    }

    func changeSortMode(to mode: SortMode) {
        sortMode = mode
        list.sortMode = mode
        refreshDisplayedItems()
        manageUseCase.saveList(list)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] updatedList in
                self?.list = updatedList
            }
            .store(in: &cancellables)
    }

    func resetList() {
        resetListUseCase.resetList(list)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] updatedList in
                self?.apply(updatedList)
            }
            .store(in: &cancellables)
    }

    func addItem(name: String, quantity: Double, unit: MeasurementUnit, category: ItemCategory) {
        let item = ShoppingItem(name: name.trimmed, quantity: quantity, unit: unit, category: category)
        manageUseCase.addItem(item, to: list)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] updatedList in
                self?.apply(updatedList)
            }
            .store(in: &cancellables)
    }

    func updateItem(_ item: ShoppingItem) {
        manageUseCase.updateItem(item, in: list)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] updatedList in
                self?.apply(updatedList)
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
            } receiveValue: { [weak self] updatedList in
                self?.apply(updatedList)
            }
            .store(in: &cancellables)
    }

    func moveUncheckedItems(from source: Int, to destination: Int) {
        var unchecked = displayedItems.filter { !$0.isChecked }
        guard source < unchecked.count, destination <= unchecked.count else { return }
        unchecked.move(fromOffsets: IndexSet(integer: source), toOffset: destination)
        manageUseCase.reorderItems(unchecked, in: list)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] updatedList in
                self?.apply(updatedList)
            }
            .store(in: &cancellables)
    }

    func item(for id: UUID) -> ShoppingItem? {
        list.items.first { $0.id == id }
    }

    private func apply(_ updatedList: ShoppingListModel) {
        list = updatedList
        listName = updatedList.name
        sortMode = updatedList.sortMode
        refreshDisplayedItems()
    }

    private func refreshDisplayedItems() {
        displayedItems = sortItemsUseCase.sortedItems(from: list.items, mode: sortMode)
    }

}
