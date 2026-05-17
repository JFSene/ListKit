import Foundation

/// Centralized localization keys for ListKit.
enum L10n {
    static let appName = String(localized: "app.name")

    enum Common {
        static let cancel = String(localized: "common.cancel")
        static let create = String(localized: "common.create")
        static let delete = String(localized: "common.delete")
        static let error = String(localized: "common.error")
        static let ok = String(localized: "common.ok")
        static let name = String(localized: "common.name")
        static let quantity = String(localized: "common.quantity")
        static let unit = String(localized: "common.unit")
        static let category = String(localized: "common.category")
    }

    enum Home {
        static let createListA11y = String(localized: "home.create_list_a11y")
        static func accessibilityList(type: String, name: String, subtitle: String) -> String {
            String(format: String(localized: "home.accessibility_list"), type, name, subtitle)
        }
        static func shoppingPending(_ count: Int) -> String {
            String(format: String(localized: "home.subtitle.shopping_pending"), count)
        }
        static func taskPending(_ count: Int) -> String {
            String(format: String(localized: "home.subtitle.task_pending"), count)
        }
        static func goalCompleted(_ percent: String) -> String {
            String(format: String(localized: "home.subtitle.goal_completed"), percent)
        }
    }

    enum ListPicker {
        static let newList = String(localized: "list_picker.new_list")
        static func newListTitle(_ typeName: String) -> String {
            String(format: String(localized: "list_picker.new_list_title"), typeName)
        }
        static let listNamePlaceholder = String(localized: "list_picker.list_name_placeholder")
    }

    enum ListType {
        static let shopping = String(localized: "list_type.shopping")
        static let task = String(localized: "list_type.task")
        static let goal = String(localized: "list_type.goal")
    }

    enum Sort {
        static let category = String(localized: "sort.category")
        static let alphabetical = String(localized: "sort.alphabetical")
        static let manual = String(localized: "sort.manual")
    }

    enum Priority {
        static let low = String(localized: "priority.low")
        static let medium = String(localized: "priority.medium")
        static let high = String(localized: "priority.high")
    }

    enum Shopping {
        static let newItem = String(localized: "shopping.new_item")
        static let editItem = String(localized: "shopping.edit_item")
        static let itemName = String(localized: "shopping.item_name")
        static let resetTitle = String(localized: "shopping.reset_title")
        static let resetMessage = String(localized: "shopping.reset_message")
        static let resetConfirm = String(localized: "shopping.reset_confirm")
    }

    enum Task {
        static let newItem = String(localized: "task.new_item")
        static let editItem = String(localized: "task.edit_item")
        static let titleField = String(localized: "task.title_field")
        static let priority = String(localized: "task.priority")
        static let dueDateToggle = String(localized: "task.due_date_toggle")
        static func dueOn(_ date: String) -> String {
            String(format: String(localized: "task.due_on"), date)
        }
        static let noDue = String(localized: "task.no_due")
    }

    enum Goal {
        static let newMilestone = String(localized: "goal.new_milestone")
        static let editMilestone = String(localized: "goal.edit_milestone")
        static let milestonePlaceholder = String(localized: "goal.milestone_placeholder")
        static func progress(_ label: String) -> String {
            String(format: String(localized: "goal.progress"), label)
        }
    }

    enum Category {
        static func name(_ key: String) -> String {
            String(localized: String.LocalizationValue("category.\(key)"))
        }
    }
}
