import Foundation

struct ListTypeOption: Identifiable {
    let type: ListType
    var id: String { type.rawValue }
    var title: String { type.displayName }
    var isEnabled: Bool { type.isAvailable }
    var subtitle: String {
        type.displayName
    }
}

final class ListTypePickerViewModel {
    let options: [ListTypeOption]

    init() {
        options = ListType.allCases.map { ListTypeOption(type: $0) }
    }
}
