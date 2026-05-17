import Combine
import CoreData
import Foundation

final class CoreDataListRepository: ListRepositoryProtocol {
    private let stack: CoreDataStack

    init(stack: CoreDataStack) {
        self.stack = stack
    }

    func fetchAllLists() -> AnyPublisher<[HomeListItem], Error> {
        Publishers.Zip3(fetchShoppingLists(), fetchTaskLists(), fetchGoalLists())
            .map { shopping, tasks, goals in
                let items: [HomeListItem] =
                    shopping.map { .shopping($0) } +
                    tasks.map { .task($0) } +
                    goals.map { .goal($0) }
                return items.sorted { $0.createdAt > $1.createdAt }
            }
            .eraseToAnyPublisher()
    }

    func fetchShoppingLists() -> AnyPublisher<[ShoppingListModel], Error> {
        performRead { context in
            try Self.fetchEntities(type: .shopping, context: context).compactMap(Self.mapShoppingList)
        }
    }

    func fetchShoppingList(id: UUID) -> AnyPublisher<ShoppingListModel?, Error> {
        performRead { context in
            guard let entity = try Self.fetchEntity(id: id, context: context) else { return nil }
            return Self.mapShoppingList(entity)
        }
    }

    func saveShoppingList(_ list: ShoppingListModel) -> AnyPublisher<ShoppingListModel, Error> {
        performWrite { context in
            let entity = try Self.upsertEntity(for: list.id, context: context)
            Self.clearItems(on: entity, context: context)
            Self.apply(list, to: entity)
            for item in list.items {
                let itemEntity = ShoppingItemEntity(context: context)
                Self.apply(item, to: itemEntity)
                itemEntity.list = entity
            }
            try self.stack.save(context: context)
            return list
        }
    }

    func fetchTaskLists() -> AnyPublisher<[TaskListModel], Error> {
        performRead { context in
            try Self.fetchEntities(type: .task, context: context).compactMap(Self.mapTaskList)
        }
    }

    func fetchTaskList(id: UUID) -> AnyPublisher<TaskListModel?, Error> {
        performRead { context in
            guard let entity = try Self.fetchEntity(id: id, context: context) else { return nil }
            return Self.mapTaskList(entity)
        }
    }

    func saveTaskList(_ list: TaskListModel) -> AnyPublisher<TaskListModel, Error> {
        performWrite { context in
            let entity = try Self.upsertEntity(for: list.id, context: context)
            Self.clearItems(on: entity, context: context)
            Self.apply(list, to: entity)
            for item in list.items {
                let itemEntity = TaskItemEntity(context: context)
                Self.apply(item, to: itemEntity)
                itemEntity.list = entity
            }
            try self.stack.save(context: context)
            return list
        }
    }

    func fetchGoalLists() -> AnyPublisher<[GoalListModel], Error> {
        performRead { context in
            try Self.fetchEntities(type: .goal, context: context).compactMap(Self.mapGoalList)
        }
    }

    func fetchGoalList(id: UUID) -> AnyPublisher<GoalListModel?, Error> {
        performRead { context in
            guard let entity = try Self.fetchEntity(id: id, context: context) else { return nil }
            return Self.mapGoalList(entity)
        }
    }

    func saveGoalList(_ list: GoalListModel) -> AnyPublisher<GoalListModel, Error> {
        performWrite { context in
            let entity = try Self.upsertEntity(for: list.id, context: context)
            Self.clearItems(on: entity, context: context)
            Self.apply(list, to: entity)
            for item in list.items {
                let itemEntity = GoalItemEntity(context: context)
                Self.apply(item, to: itemEntity)
                itemEntity.list = entity
            }
            try self.stack.save(context: context)
            return list
        }
    }

    func deleteList(id: UUID) -> AnyPublisher<Void, Error> {
        performWrite { context in
            if let entity = try Self.fetchEntity(id: id, context: context) {
                context.delete(entity)
                try self.stack.save(context: context)
            }
        }
    }

    private func performRead<T>(_ block: @escaping (NSManagedObjectContext) throws -> T) -> AnyPublisher<T, Error> {
        Future { promise in
            let context = self.stack.viewContext
            context.perform {
                do {
                    promise(.success(try block(context)))
                } catch {
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }

    private func performWrite<T>(_ block: @escaping (NSManagedObjectContext) throws -> T) -> AnyPublisher<T, Error> {
        Future { promise in
            let context = self.stack.newBackgroundContext()
            context.perform {
                do {
                    let value = try block(context)
                    promise(.success(value))
                } catch {
                    promise(.failure(error))
                }
            }
        }
        .eraseToAnyPublisher()
    }

    private static func fetchEntities(type: ListType, context: NSManagedObjectContext) throws -> [ListEntity] {
        let request = ListEntity.fetchRequest()
        request.predicate = NSPredicate(format: "typeRaw == %@", type.rawValue)
        request.sortDescriptors = [NSSortDescriptor(key: "createdAt", ascending: false)]
        return try context.fetch(request)
    }

    private static func fetchEntity(id: UUID, context: NSManagedObjectContext) throws -> ListEntity? {
        let request = ListEntity.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try context.fetch(request).first
    }

    private static func upsertEntity(for id: UUID, context: NSManagedObjectContext) throws -> ListEntity {
        if let existing = try fetchEntity(id: id, context: context) {
            return existing
        }
        return ListEntity(context: context)
    }

    private static func clearItems(on entity: ListEntity, context: NSManagedObjectContext) {
        (entity.shoppingItems as? Set<ShoppingItemEntity>)?.forEach { context.delete($0) }
        (entity.taskItems as? Set<TaskItemEntity>)?.forEach { context.delete($0) }
        (entity.goalItems as? Set<GoalItemEntity>)?.forEach { context.delete($0) }
    }

    private static func mapShoppingList(_ entity: ListEntity) -> ShoppingListModel? {
        guard let id = entity.id,
              let name = entity.name,
              entity.typeRaw == ListType.shopping.rawValue,
              let sortModeRaw = entity.sortModeRaw,
              let sortMode = SortMode(rawValue: sortModeRaw),
              let createdAt = entity.createdAt
        else { return nil }

        let items = (entity.shoppingItems as? Set<ShoppingItemEntity> ?? [])
            .compactMap(mapShoppingItem)
            .sorted { $0.sortIndex < $1.sortIndex }

        return ShoppingListModel(id: id, name: name, items: items, sortMode: sortMode, createdAt: createdAt)
    }

    private static func mapTaskList(_ entity: ListEntity) -> TaskListModel? {
        guard let id = entity.id,
              let name = entity.name,
              entity.typeRaw == ListType.task.rawValue,
              let createdAt = entity.createdAt
        else { return nil }

        let items = (entity.taskItems as? Set<TaskItemEntity> ?? [])
            .compactMap(mapTaskItem)
            .sorted { $0.sortIndex < $1.sortIndex }

        return TaskListModel(id: id, name: name, items: items, createdAt: createdAt)
    }

    private static func mapGoalList(_ entity: ListEntity) -> GoalListModel? {
        guard let id = entity.id,
              let name = entity.name,
              entity.typeRaw == ListType.goal.rawValue,
              let createdAt = entity.createdAt
        else { return nil }

        let items = (entity.goalItems as? Set<GoalItemEntity> ?? [])
            .compactMap(mapGoalItem)
            .sorted { $0.sortIndex < $1.sortIndex }

        return GoalListModel(id: id, name: name, items: items, createdAt: createdAt)
    }

    private static func mapShoppingItem(_ entity: ShoppingItemEntity) -> ShoppingItem? {
        guard let id = entity.id,
              let name = entity.name,
              let unitRaw = entity.unitRaw,
              let unit = MeasurementUnit(rawValue: unitRaw),
              let categoryRaw = entity.categoryRaw,
              let category = ItemCategory.fromStored(categoryRaw)
        else { return nil }

        return ShoppingItem(
            id: id,
            name: name,
            quantity: entity.quantity,
            unit: unit,
            category: category,
            isChecked: entity.isChecked,
            checkedAt: entity.checkedAt,
            sortIndex: Int(entity.sortIndex)
        )
    }

    private static func mapTaskItem(_ entity: TaskItemEntity) -> TaskItem? {
        guard let id = entity.id,
              let name = entity.name,
              let priorityRaw = entity.priorityRaw,
              let priority = TaskPriority(rawValue: priorityRaw)
        else { return nil }

        return TaskItem(
            id: id,
            title: name,
            isCompleted: entity.isCompleted,
            priority: priority,
            dueDate: entity.dueDate,
            completedAt: entity.completedAt,
            sortIndex: Int(entity.sortIndex)
        )
    }

    private static func mapGoalItem(_ entity: GoalItemEntity) -> GoalItem? {
        guard let id = entity.id, let name = entity.name else { return nil }
        return GoalItem(
            id: id,
            title: name,
            isCompleted: entity.isCompleted,
            completedAt: entity.completedAt,
            sortIndex: Int(entity.sortIndex)
        )
    }

    private static func apply(_ list: ShoppingListModel, to entity: ListEntity) {
        entity.id = list.id
        entity.name = list.name
        entity.typeRaw = ListType.shopping.rawValue
        entity.sortModeRaw = list.sortMode.rawValue
        entity.createdAt = list.createdAt
    }

    private static func apply(_ list: TaskListModel, to entity: ListEntity) {
        entity.id = list.id
        entity.name = list.name
        entity.typeRaw = ListType.task.rawValue
        entity.sortModeRaw = SortMode.manual.rawValue
        entity.createdAt = list.createdAt
    }

    private static func apply(_ list: GoalListModel, to entity: ListEntity) {
        entity.id = list.id
        entity.name = list.name
        entity.typeRaw = ListType.goal.rawValue
        entity.sortModeRaw = SortMode.manual.rawValue
        entity.createdAt = list.createdAt
    }

    private static func apply(_ item: ShoppingItem, to entity: ShoppingItemEntity) {
        entity.id = item.id
        entity.name = item.name
        entity.quantity = item.quantity
        entity.unitRaw = item.unit.rawValue
        entity.categoryRaw = item.category.rawValue
        entity.isChecked = item.isChecked
        entity.checkedAt = item.checkedAt
        entity.sortIndex = Int32(item.sortIndex)
    }

    private static func apply(_ item: TaskItem, to entity: TaskItemEntity) {
        entity.id = item.id
        entity.name = item.title
        entity.isCompleted = item.isCompleted
        entity.priorityRaw = item.priority.rawValue
        entity.dueDate = item.dueDate
        entity.completedAt = item.completedAt
        entity.sortIndex = Int32(item.sortIndex)
    }

    private static func apply(_ item: GoalItem, to entity: GoalItemEntity) {
        entity.id = item.id
        entity.name = item.title
        entity.isCompleted = item.isCompleted
        entity.completedAt = item.completedAt
        entity.sortIndex = Int32(item.sortIndex)
    }
}
