import Combine
import Foundation

protocol SortItemsUseCaseProtocol {
    func sortedItems(from items: [ShoppingItem], mode: SortMode) -> [ShoppingItem]
}

protocol ToggleItemUseCaseProtocol {
    func toggle(item: ShoppingItem, in list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error>
}

protocol ResetListUseCaseProtocol {
    func resetList(_ list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error>
}

protocol ManageShoppingListUseCaseProtocol {
    func addItem(_ item: ShoppingItem, to list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error>
    func updateItem(_ item: ShoppingItem, in list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error>
    func deleteItem(id: UUID, from list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error>
    func reorderItems(_ items: [ShoppingItem], in list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error>
    func createList(name: String) -> AnyPublisher<ShoppingListModel, Error>
    func saveList(_ list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error>
}
