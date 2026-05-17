import Combine
import XCTest
@testable import ListKit

final class ResetListUseCaseTests: XCTestCase {
    private var repository: MockListRepository!
    private var sut: ResetListUseCase!
    private var cancellables = Set<AnyCancellable>()

    override func setUp() {
        super.setUp()
        repository = MockListRepository()
        sut = ResetListUseCase(repository: repository)
    }

    func test_reset_unchecksAllItems() {
        var list = ShoppingListModel.mock()
        list.items = list.items.map {
            var item = $0
            item.isChecked = true
            item.checkedAt = Date()
            return item
        }
        let expectation = expectation(description: "reset")

        sut.resetList(list)
            .sink { completion in
                if case .failure = completion { XCTFail("Should not fail") }
            } receiveValue: { updated in
                XCTAssertTrue(updated.items.allSatisfy { !$0.isChecked })
                XCTAssertTrue(updated.items.allSatisfy { $0.checkedAt == nil })
                expectation.fulfill()
            }
            .store(in: &cancellables)

        wait(for: [expectation], timeout: 1)
    }
}
