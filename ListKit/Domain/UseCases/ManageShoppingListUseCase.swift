import Combine
import Foundation

final class ManageShoppingListUseCase: ManageShoppingListUseCaseProtocol {
    private let repository: ListRepositoryProtocol

    init(repository: ListRepositoryProtocol) {
        self.repository = repository
    }

    func addItem(_ item: ShoppingItem, to list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error> {
        var updatedList = list
        var newItem = item
        let maxIndex = list.items.map(\.sortIndex).max() ?? -1
        newItem.sortIndex = maxIndex + 1
        updatedList.items.append(newItem)
        return repository.saveShoppingList(updatedList)
    }

    func updateItem(_ item: ShoppingItem, in list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error> {
        var updatedList = list
        guard let index = updatedList.items.firstIndex(where: { $0.id == item.id }) else {
            return Just(list).setFailureType(to: Error.self).eraseToAnyPublisher()
        }
        updatedList.items[index] = item
        return repository.saveShoppingList(updatedList)
    }

    func deleteItem(id: UUID, from list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error> {
        var updatedList = list
        updatedList.items.removeAll { $0.id == id }
        return repository.saveShoppingList(updatedList)
    }

    func reorderItems(_ items: [ShoppingItem], in list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error> {
        var updatedList = list
        var reindexed = items
        for index in reindexed.indices {
            reindexed[index].sortIndex = index
        }
        let checkedIDs = Set(list.items.filter(\.isChecked).map(\.id))
        let checked = list.items.filter { checkedIDs.contains($0.id) }
        updatedList.items = reindexed + checked
        updatedList.sortMode = .manual
        return repository.saveShoppingList(updatedList)
    }

    func createList(name: String) -> AnyPublisher<ShoppingListModel, Error> {
        let list = ShoppingListModel(name: name)
        return repository.saveShoppingList(list)
    }

    func saveList(_ list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error> {
        repository.saveShoppingList(list)
    }
}
