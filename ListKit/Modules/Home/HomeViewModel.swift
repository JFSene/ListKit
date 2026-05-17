import Combine
import Foundation

final class HomeViewModel {
    @Published private(set) var lists: [HomeListItem] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?

    private let repository: ListRepositoryProtocol
    private let manageShoppingUseCase: ManageShoppingListUseCaseProtocol
    private let manageTaskUseCase: ManageTaskListUseCaseProtocol
    private let manageGoalUseCase: ManageGoalListUseCaseProtocol
    private var cancellables = Set<AnyCancellable>()

    init(
        repository: ListRepositoryProtocol,
        manageShoppingUseCase: ManageShoppingListUseCaseProtocol,
        manageTaskUseCase: ManageTaskListUseCaseProtocol,
        manageGoalUseCase: ManageGoalListUseCaseProtocol
    ) {
        self.repository = repository
        self.manageShoppingUseCase = manageShoppingUseCase
        self.manageTaskUseCase = manageTaskUseCase
        self.manageGoalUseCase = manageGoalUseCase
    }

    func loadLists() {
        isLoading = true
        repository.fetchAllLists()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                self?.isLoading = false
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] lists in
                self?.lists = lists
            }
            .store(in: &cancellables)
    }

    func createList(named name: String, type: ListType) {
        let trimmed = name.trimmed
        guard trimmed.isNotEmpty else { return }

        let publisher: AnyPublisher<HomeListItem, Error>
        switch type {
        case .shopping:
            publisher = manageShoppingUseCase.createList(name: trimmed).map(HomeListItem.shopping).eraseToAnyPublisher()
        case .task:
            publisher = manageTaskUseCase.createList(name: trimmed).map(HomeListItem.task).eraseToAnyPublisher()
        case .goal:
            publisher = manageGoalUseCase.createList(name: trimmed).map(HomeListItem.goal).eraseToAnyPublisher()
        }

        publisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] item in
                self?.lists.insert(item, at: 0)
            }
            .store(in: &cancellables)
    }

    func deleteList(id: UUID) {
        repository.deleteList(id: id)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] completion in
                if case let .failure(error) = completion {
                    self?.errorMessage = error.localizedDescription
                }
            } receiveValue: { [weak self] _ in
                self?.lists.removeAll { $0.id == id }
            }
            .store(in: &cancellables)
    }
}
