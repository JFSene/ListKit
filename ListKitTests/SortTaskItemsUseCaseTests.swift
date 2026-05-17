import XCTest
@testable import ListKit

final class SortTaskItemsUseCaseTests: XCTestCase {
    private var sut: SortTaskItemsUseCase!

    override func setUp() {
        super.setUp()
        sut = SortTaskItemsUseCase()
    }

    func test_pendingSortedByPriorityThenDueDate() {
        let items = [
            TaskItem(title: "Low", priority: .low, dueDate: Date().addingTimeInterval(100)),
            TaskItem(title: "High", priority: .high),
            TaskItem(title: "Medium", priority: .medium, dueDate: Date())
        ]
        let sorted = sut.sortedItems(from: items)
        XCTAssertEqual(sorted.map(\.title), ["High", "Medium", "Low"])
    }

    func test_completedItemsAppearAfterPending() {
        let items = [
            TaskItem(title: "Done", isCompleted: true, completedAt: Date()),
            TaskItem(title: "Todo", isCompleted: false)
        ]
        let sorted = sut.sortedItems(from: items)
        XCTAssertEqual(sorted.map(\.title), ["Todo", "Done"])
    }
}
