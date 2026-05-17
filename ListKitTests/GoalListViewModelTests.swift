import Combine
import XCTest
@testable import ListKit

final class GoalListViewModelTests: XCTestCase {
    private var repository: MockListRepository!
    private var sut: GoalListViewModel!
    private var cancellables = Set<AnyCancellable>()

    override func setUp() {
        super.setUp()
        repository = MockListRepository(goalLists: [.mock()])
        sut = GoalListViewModel(
            list: .mock(),
            manageUseCase: ManageGoalListUseCase(repository: repository),
            sortUseCase: SortGoalItemsUseCase()
        )
    }

    func test_toggleItem_updatesProgress() {
        let expectation = expectation(description: "toggle")
        sut.$progress
            .dropFirst(2)
            .sink { progress in
                XCTAssertEqual(progress, 1.0 / 3.0, accuracy: 0.01)
                expectation.fulfill()
            }
            .store(in: &cancellables)

        let first = sut.displayedItems.first { !$0.isCompleted }!
        sut.toggleItem(first)
        wait(for: [expectation], timeout: 1)
    }
}
