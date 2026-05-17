import Combine
import Foundation

final class ResetListUseCase: ResetListUseCaseProtocol {
    private let repository: ListRepositoryProtocol

    init(repository: ListRepositoryProtocol) {
        self.repository = repository
    }

    func resetList(_ list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error> {
        var updatedList = list
        updatedList.items = list.items.map { item in
            var reset = item
            reset.isChecked = false
            reset.checkedAt = nil
            return reset
        }
        return repository.saveShoppingList(updatedList)
    }
}
