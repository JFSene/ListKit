import Foundation

enum SortMode: String, Codable, CaseIterable {
    case category
    case alphabetical
    case manual

    var displayName: String {
        switch self {
        case .category: return L10n.Sort.category
        case .alphabetical: return L10n.Sort.alphabetical
        case .manual: return L10n.Sort.manual
        }
    }
}
