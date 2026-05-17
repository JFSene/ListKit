import Combine
import XCTest
@testable import ListKit

final class ToggleItemUseCaseTests: XCTestCase {
    private var repository: MockListRepository!
    private var sut: ToggleItemUseCase!
    private var cancellables = Set<AnyCancellable>()

    override func setUp() {
        super.setUp()
        repository = MockListRepository()
        sut = ToggleItemUseCase(repository: repository)
    }

    func test_toggle_setsCheckedAtAndPersists() {
        let list = ShoppingListModel.mock()
        let item = list.items[0]
        let expectation = expectation(description: "toggle")

        sut.toggle(item: item, in: list)
            .sink { completion in
                if case .failure = completion { XCTFail("Should not fail") }
            } receiveValue: { updated in
                let toggled = updated.items.first { $0.id == item.id }
                XCTAssertTrue(toggled?.isChecked == true)
                XCTAssertNotNil(toggled?.checkedAt)
                expectation.fulfill()
            }
            .store(in: &cancellables)

        wait(for: [expectation], timeout: 1)
    }
}
