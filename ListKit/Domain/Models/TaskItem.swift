import Foundation

enum TaskPriority: String, Codable, CaseIterable {
    case low
    case medium
    case high

    var displayName: String {
        switch self {
        case .low: return L10n.Priority.low
        case .medium: return L10n.Priority.medium
        case .high: return L10n.Priority.high
        }
    }
}

struct TaskItem: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var isCompleted: Bool
    var priority: TaskPriority
    var dueDate: Date?
    var completedAt: Date?
    var sortIndex: Int

    init(
        id: UUID = UUID(),
        title: String,
        isCompleted: Bool = false,
        priority: TaskPriority = .medium,
        dueDate: Date? = nil,
        completedAt: Date? = nil,
        sortIndex: Int = 0
    ) {
        self.id = id
        self.title = title
        self.isCompleted = isCompleted
        self.priority = priority
        self.dueDate = dueDate
        self.completedAt = completedAt
        self.sortIndex = sortIndex
    }
}
