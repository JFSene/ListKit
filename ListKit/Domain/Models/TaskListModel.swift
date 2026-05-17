import Foundation

struct TaskListModel: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var items: [TaskItem]
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        items: [TaskItem] = [],
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.items = items
        self.createdAt = createdAt
    }

    var listModel: ListModel {
        ListModel(id: id, name: name, type: .task, createdAt: createdAt)
    }

    var pendingCount: Int {
        items.filter { !$0.isCompleted }.count
    }
}

extension TaskListModel {
    static func mock(name: String = "Tarefas") -> TaskListModel {
        TaskListModel(
            name: name,
            items: [
                TaskItem(title: "Revisar PR", priority: .high, dueDate: Date().addingTimeInterval(86400)),
                TaskItem(title: "Enviar relatório", priority: .medium)
            ]
        )
    }
}
