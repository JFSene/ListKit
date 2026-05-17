import UIKit

final class ShoppingListCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController

    private let dependencies: AppDependencies
    private let list: ShoppingListModel

    init(
        navigationController: UINavigationController,
        dependencies: AppDependencies,
        list: ShoppingListModel
    ) {
        self.navigationController = navigationController
        self.dependencies = dependencies
        self.list = list
    }

    func start() {
        let viewModel = ShoppingListViewModel(
            list: list,
            toggleItemUseCase: dependencies.toggleItemUseCase,
            sortItemsUseCase: dependencies.sortItemsUseCase,
            resetListUseCase: dependencies.resetListUseCase,
            manageUseCase: dependencies.manageShoppingListUseCase
        )
        let viewController = ShoppingListViewController(viewModel: viewModel)
        viewController.onAddItem = { [weak self] in
            self?.presentAddItem(viewModel: viewModel)
        }
        viewController.onEditItem = { [weak self] item in
            self?.presentEditItem(item, viewModel: viewModel)
        }
        navigationController.pushViewController(viewController, animated: true)
    }

    private func presentAddItem(viewModel: ShoppingListViewModel) {
        let nav = UINavigationController()
        let addVC = AddItemViewController { name, quantity, unit, category in
            viewModel.addItem(name: name, quantity: quantity, unit: unit, category: category)
        }
        nav.viewControllers = [addVC]
        BottomSheet.configure(nav, detents: [.large()])
        navigationController.present(nav, animated: true)
    }

    private func presentEditItem(_ item: ShoppingItem, viewModel: ShoppingListViewModel) {
        let nav = UINavigationController()
        let addVC = AddItemViewController(item: item) { name, quantity, unit, category in
            var updated = item
            updated.name = name
            updated.quantity = quantity
            updated.unit = unit
            updated.category = category
            viewModel.updateItem(updated)
        }
        nav.viewControllers = [addVC]
        BottomSheet.configure(nav, detents: [.large()])
        navigationController.present(nav, animated: true)
    }
}
