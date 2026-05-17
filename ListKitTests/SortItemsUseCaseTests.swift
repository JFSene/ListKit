import XCTest
@testable import ListKit

final class SortItemsUseCaseTests: XCTestCase {
    private var sut: SortItemsUseCase!

    override func setUp() {
        super.setUp()
        sut = SortItemsUseCase()
    }

    func test_checkedItemsAppearAfterUnchecked_sortedByCheckedAt() {
        let now = Date()
        let items = [
            ShoppingItem(name: "A", isChecked: true, checkedAt: now.addingTimeInterval(-100)),
            ShoppingItem(name: "B", isChecked: false),
            ShoppingItem(name: "C", isChecked: true, checkedAt: now)
        ]

        let sorted = sut.sortedItems(from: items, mode: .alphabetical)
        XCTAssertEqual(sorted.map(\.name), ["B", "C", "A"])
    }

    func test_sortByCategory_groupsAlphabeticallyWithinCategory() {
        let items = [
            ShoppingItem(name: "Banana", category: .produce, sortIndex: 2),
            ShoppingItem(name: "Leite", category: .dairy, sortIndex: 0),
            ShoppingItem(name: "Abacaxi", category: .produce, sortIndex: 1)
        ]

        let sorted = sut.sortedItems(from: items, mode: .category)
        XCTAssertEqual(sorted.map(\.name), ["Leite", "Abacaxi", "Banana"])
    }

    func test_sortManual_usesSortIndex() {
        let items = [
            ShoppingItem(name: "C", sortIndex: 2),
            ShoppingItem(name: "A", sortIndex: 0),
            ShoppingItem(name: "B", sortIndex: 1)
        ]

        let sorted = sut.sortedItems(from: items, mode: .manual)
        XCTAssertEqual(sorted.map(\.name), ["A", "B", "C"])
    }
}
