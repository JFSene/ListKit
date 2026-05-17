import Combine
import Foundation

final class ToggleItemUseCase: ToggleItemUseCaseProtocol {
    private let repository: ListRepositoryProtocol

    init(repository: ListRepositoryProtocol) {
        self.repository = repository
    }

    func toggle(item: ShoppingItem, in list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error> {
        var updatedList = list
        guard let index = updatedList.items.firstIndex(where: { $0.id == item.id }) else {
            return Just(list).setFailureType(to: Error.self).eraseToAnyPublisher()
        }

        var updatedItem = updatedList.items[index]
        updatedItem.isChecked.toggle()
        updatedItem.checkedAt = updatedItem.isChecked ? Date() : nil
        updatedList.items[index] = updatedItem

        return repository.saveShoppingList(updatedList)
    }
}
