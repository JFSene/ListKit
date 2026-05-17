import Foundation

struct ListModel: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    let type: ListType
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        type: ListType,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.createdAt = createdAt
    }
}
