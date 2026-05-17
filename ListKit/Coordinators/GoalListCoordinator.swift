import UIKit

final class GoalListCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController

    private let dependencies: AppDependencies
    private let list: GoalListModel

    init(
        navigationController: UINavigationController,
        dependencies: AppDependencies,
        list: GoalListModel
    ) {
        self.navigationController = navigationController
        self.dependencies = dependencies
        self.list = list
    }

    func start() {
        let viewModel = GoalListViewModel(
            list: list,
            manageUseCase: dependencies.manageGoalListUseCase,
            sortUseCase: dependencies.sortGoalItemsUseCase
        )
        let viewController = GoalListViewController(viewModel: viewModel)
        viewController.onAddItem = { [weak self] in
            self?.presentAddGoal(viewModel: viewModel)
        }
        viewController.onEditItem = { [weak self] item in
            self?.presentEditGoal(item, viewModel: viewModel)
        }
        navigationController.pushViewController(viewController, animated: true)
    }

    private func presentAddGoal(viewModel: GoalListViewModel) {
        let nav = UINavigationController()
        let addVC = AddGoalViewController { title in
            viewModel.addItem(title: title)
        }
        nav.viewControllers = [addVC]
        BottomSheet.configure(nav, detents: [.medium()])
        navigationController.present(nav, animated: true)
    }

    private func presentEditGoal(_ item: GoalItem, viewModel: GoalListViewModel) {
        let nav = UINavigationController()
        let addVC = AddGoalViewController(item: item) { title in
            var updated = item
            updated.title = title
            viewModel.updateItem(updated)
        }
        nav.viewControllers = [addVC]
        BottomSheet.configure(nav, detents: [.medium()])
        navigationController.present(nav, animated: true)
    }
}
