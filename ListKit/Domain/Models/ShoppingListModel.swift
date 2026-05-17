import Foundation

struct ShoppingListModel: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var items: [ShoppingItem]
    var sortMode: SortMode
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        items: [ShoppingItem] = [],
        sortMode: SortMode = .category,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.items = items
        self.sortMode = sortMode
        self.createdAt = createdAt
    }

    var listModel: ListModel {
        ListModel(id: id, name: name, type: .shopping, createdAt: createdAt)
    }
}

extension ShoppingListModel {
    static func mock(name: String = "Mercado") -> ShoppingListModel {
        ShoppingListModel(
            name: name,
            items: [
                .mock(name: "Banana", category: .produce, sortIndex: 0),
                .mock(name: "Leite", category: .dairy, sortIndex: 1),
                .mock(name: "Detergente", category: .cleaning, sortIndex: 2)
            ]
        )
    }
}
