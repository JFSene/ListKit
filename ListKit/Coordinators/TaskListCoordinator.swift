import UIKit

final class TaskListCoordinator: Coordinator {
    var childCoordinators: [Coordinator] = []
    var navigationController: UINavigationController

    private let dependencies: AppDependencies
    private let list: TaskListModel

    init(
        navigationController: UINavigationController,
        dependencies: AppDependencies,
        list: TaskListModel
    ) {
        self.navigationController = navigationController
        self.dependencies = dependencies
        self.list = list
    }

    func start() {
        let viewModel = TaskListViewModel(
            list: list,
            manageUseCase: dependencies.manageTaskListUseCase,
            sortUseCase: dependencies.sortTaskItemsUseCase
        )
        let viewController = TaskListViewController(viewModel: viewModel)
        viewController.onAddItem = { [weak self] in
            self?.presentAddTask(viewModel: viewModel)
        }
        viewController.onEditItem = { [weak self] item in
            self?.presentEditTask(item, viewModel: viewModel)
        }
        navigationController.pushViewController(viewController, animated: true)
    }

    private func presentAddTask(viewModel: TaskListViewModel) {
        let nav = UINavigationController()
        let addVC = AddTaskViewController { title, priority, dueDate in
            viewModel.addItem(title: title, priority: priority, dueDate: dueDate)
        }
        nav.viewControllers = [addVC]
        BottomSheet.configure(nav, detents: [.large()])
        navigationController.present(nav, animated: true)
    }

    private func presentEditTask(_ item: TaskItem, viewModel: TaskListViewModel) {
        let nav = UINavigationController()
        let addVC = AddTaskViewController(item: item) { title, priority, dueDate in
            var updated = item
            updated.title = title
            updated.priority = priority
            updated.dueDate = dueDate
            viewModel.updateItem(updated)
        }
        nav.viewControllers = [addVC]
        BottomSheet.configure(nav, detents: [.large()])
        navigationController.present(nav, animated: true)
    }
}
