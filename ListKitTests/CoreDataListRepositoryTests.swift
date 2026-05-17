import Combine
import XCTest
@testable import ListKit

final class CoreDataListRepositoryTests: XCTestCase {
    private var stack: CoreDataStack!
    private var sut: CoreDataListRepository!
    private var cancellables = Set<AnyCancellable>()

    override func setUp() {
        super.setUp()
        stack = CoreDataStack(inMemory: true)
        sut = CoreDataListRepository(stack: stack)
    }

    func test_saveAndFetchShoppingList() {
        let list = ShoppingListModel(name: "Feira", items: [.mock(name: "Arroz")])
        let expectation = expectation(description: "save")
        sut.saveShoppingList(list)
            .flatMap { [unowned self] _ in self.sut.fetchShoppingList(id: list.id) }
            .sink { completion in
                if case .failure = completion { XCTFail("Should not fail") }
            } receiveValue: { fetched in
                XCTAssertEqual(fetched?.name, "Feira")
                XCTAssertEqual(fetched?.items.count, 1)
                expectation.fulfill()
            }
            .store(in: &cancellables)
        wait(for: [expectation], timeout: 2)
    }

    func test_saveAndFetchTaskList() {
        let list = TaskListModel(name: "Trabalho", items: [TaskItem(title: "Email")])
        let expectation = expectation(description: "task")
        sut.saveTaskList(list)
            .flatMap { [unowned self] _ in self.sut.fetchTaskList(id: list.id) }
            .sink { completion in
                if case .failure = completion { XCTFail("Should not fail") }
            } receiveValue: { fetched in
                XCTAssertEqual(fetched?.name, "Trabalho")
                XCTAssertEqual(fetched?.items.first?.title, "Email")
                expectation.fulfill()
            }
            .store(in: &cancellables)
        wait(for: [expectation], timeout: 2)
    }

    func test_fetchAllLists_returnsMixedTypes() {
        let expectation = expectation(description: "all")
        let shopping = ShoppingListModel(name: "Mercado")
        let task = TaskListModel(name: "Tarefas")
        sut.saveShoppingList(shopping)
            .flatMap { [unowned self] _ in self.sut.saveTaskList(task) }
            .flatMap { [unowned self] _ in self.sut.fetchAllLists() }
            .sink { completion in
                if case .failure = completion { XCTFail("Should not fail") }
            } receiveValue: { items in
                XCTAssertEqual(items.count, 2)
                XCTAssertTrue(items.contains { $0.type == .shopping })
                XCTAssertTrue(items.contains { $0.type == .task })
                expectation.fulfill()
            }
            .store(in: &cancellables)
        wait(for: [expectation], timeout: 2)
    }
}
