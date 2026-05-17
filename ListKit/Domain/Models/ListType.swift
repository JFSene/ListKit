import Foundation

enum ListType: String, Codable, CaseIterable {
    case shopping
    case task
    case goal

    var displayName: String {
        switch self {
        case .shopping: return L10n.ListType.shopping
        case .task: return L10n.ListType.task
        case .goal: return L10n.ListType.goal
        }
    }

    var isAvailable: Bool { true }
}
