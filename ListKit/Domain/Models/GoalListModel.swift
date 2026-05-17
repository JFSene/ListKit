import Foundation

struct GoalListModel: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var items: [GoalItem]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        items: [GoalItem] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.items = items
        self.createdAt = createdAt
    }

    var listModel: ListModel {
        ListModel(id: id, name: name, type: .goal, createdAt: createdAt)
    }

    var progress: Double {
        guard !items.isEmpty else { return 0 }
        let completed = items.filter(\.isCompleted).count
        return Double(completed) / Double(items.count)
    }

    var progressLabel: String {
        let percent = Int(progress * 100)
        return "\(percent)%"
    }
}

extension GoalListModel {
    static func mock(name: String = "Meta Q2") -> GoalListModel {
        GoalListModel(
            name: name,
            items: [
                GoalItem(title: "Definir escopo", isCompleted: true),
                GoalItem(title: "Implementar MVP"),
                GoalItem(title: "Publicar na App Store")
            ]
        )
    }
}
