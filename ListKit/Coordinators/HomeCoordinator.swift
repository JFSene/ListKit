import UIKit

final class HomeCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController
    private let dependencies: AppDependencies

    init(navigationController: UINavigationController, dependencies: AppDependencies) {
        self.navigationController = navigationController
        self.dependencies = dependencies
    }

    func start() {
        let viewModel = HomeViewModel(
            repository: dependencies.repository,
            manageShoppingUseCase: dependencies.manageShoppingListUseCase,
            manageTaskUseCase: dependencies.manageTaskListUseCase,
            manageGoalUseCase: dependencies.manageGoalListUseCase
        )
        let viewController = HomeViewController(viewModel: viewModel)
        viewController.onCreateList = { [weak self] in
            self?.showListTypePicker(homeViewModel: viewModel)
        }
        viewController.onSelectList = { [weak self] item in
            self?.showList(item)
        }
        navigationController.setViewControllers([viewController], animated: false)
    }

    private func showListTypePicker(homeViewModel: HomeViewModel) {
        let pickerVM = ListTypePickerViewModel()
        let pickerVC = ListTypePickerViewController(viewModel: pickerVM)
        BottomSheet.configure(pickerVC)
        pickerVC.onSelectType = { [weak self] type in
            self?.promptNewListName(type: type, homeViewModel: homeViewModel)
        }
        navigationController.present(pickerVC, animated: true)
    }

    private func promptNewListName(type: ListType, homeViewModel: HomeViewModel) {
        let alert = UIAlertController(
            title: L10n.ListPicker.newListTitle(type.displayName),
            message: nil,
            preferredStyle: .alert
        )
        alert.addTextField { field in
            field.placeholder = L10n.ListPicker.listNamePlaceholder
        }
        alert.addAction(UIAlertAction(title: L10n.Common.cancel, style: .cancel))
        alert.addAction(UIAlertAction(title: L10n.Common.create, style: .default) { _ in
            let name = alert.textFields?.first?.text ?? type.displayName
            homeViewModel.createList(named: name, type: type)
        })
        navigationController.present(alert, animated: true)
    }

    private func showList(_ item: HomeListItem) {
        switch item {
        case .shopping(let list):
            let coordinator = ShoppingListCoordinator(
                navigationController: navigationController,
                dependencies: dependencies,
                list: list
            )
            addChild(coordinator)
            coordinator.start()
        case .task(let list):
            let coordinator = TaskListCoordinator(
                navigationController: navigationController,
                dependencies: dependencies,
                list: list
            )
            addChild(coordinator)
            coordinator.start()
        case .goal(let list):
            let coordinator = GoalListCoordinator(
                navigationController: navigationController,
                dependencies: dependencies,
                list: list
            )
            addChild(coordinator)
            coordinator.start()
        }
    }
}
