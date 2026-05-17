import Combine
import XCTest
@testable import ListKit

final class ShoppingListViewModelTests: XCTestCase {
    private var mockRepository: MockListRepository!
    private var sut: ShoppingListViewModel!
    private var cancellables = Set<AnyCancellable>()

    override func setUp() {
        super.setUp()
        mockRepository = MockListRepository()
        sut = ShoppingListViewModel(
            list: .mock(),
            toggleItemUseCase: ToggleItemUseCase(repository: mockRepository),
            sortItemsUseCase: SortItemsUseCase(),
            resetListUseCase: ResetListUseCase(repository: mockRepository),
            manageUseCase: ManageShoppingListUseCase(repository: mockRepository)
        )
    }

    func test_toggleItem_movesCheckedItemToBottom() {
        let expectation = expectation(description: "toggle")
        let firstItem = sut.displayedItems.first!

        sut.$displayedItems
            .dropFirst()
            .sink { items in
                let lastItem = items.last!
                XCTAssertEqual(lastItem.id, firstItem.id)
                XCTAssertTrue(lastItem.isChecked)
                expectation.fulfill()
            }
            .store(in: &cancellables)

        sut.toggleItem(firstItem)
        wait(for: [expectation], timeout: 1)
    }

    func test_resetList_unchecksAllItems() {
        let toggleExpectation = expectation(description: "toggle")
        toggleExpectation.expectedFulfillmentCount = 2

        sut.$displayedItems
            .dropFirst()
            .sink { _ in toggleExpectation.fulfill() }
            .store(in: &cancellables)

        sut.toggleItem(sut.displayedItems[0])
        sut.toggleItem(sut.displayedItems[0])

        wait(for: [toggleExpectation], timeout: 1)

        let resetExpectation = expectation(description: "reset")
        sut.$displayedItems
            .dropFirst()
            .sink { items in
                XCTAssertTrue(items.allSatisfy { !$0.isChecked })
                resetExpectation.fulfill()
            }
            .store(in: &cancellables)

        sut.resetList()
        wait(for: [resetExpectation], timeout: 1)
    }

    func test_sortByCategory_groupsItemsCorrectly() {
        sut.changeSortMode(to: .category)
        let unchecked = sut.displayedItems.filter { !$0.isChecked }
        let categories = unchecked.map { $0.category.rawValue }
        XCTAssertEqual(categories, categories.sorted())
    }
}
