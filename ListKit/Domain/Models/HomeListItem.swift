import Foundation

enum HomeListItem: Identifiable, Hashable {
    case shopping(ShoppingListModel)
    case task(TaskListModel)
    case goal(GoalListModel)

    var id: UUID {
        switch self {
        case .shopping(let list): return list.id
        case .task(let list): return list.id
        case .goal(let list): return list.id
        }
    }

    var name: String {
        switch self {
        case .shopping(let list): return list.name
        case .task(let list): return list.name
        case .goal(let list): return list.name
        }
    }

    var type: ListType {
        switch self {
        case .shopping: return .shopping
        case .task: return .task
        case .goal: return .goal
        }
    }

    var subtitle: String {
        switch self {
        case .shopping(let list):
            let pending = list.items.filter { !$0.isChecked }.count
            return L10n.Home.shoppingPending(pending)
        case .task(let list):
            return L10n.Home.taskPending(list.pendingCount)
        case .goal(let list):
            return L10n.Home.goalCompleted(list.progressLabel)
        }
    }

    var createdAt: Date {
        switch self {
        case .shopping(let list): return list.createdAt
        case .task(let list): return list.createdAt
        case .goal(let list): return list.createdAt
        }
    }
}
