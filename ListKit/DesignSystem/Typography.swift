import UIKit

enum AppTypography {
    static func title() -> UIFont { .preferredFont(forTextStyle: .title2) }
    static func headline() -> UIFont { .preferredFont(forTextStyle: .headline) }
    static func body() -> UIFont { .preferredFont(forTextStyle: .body) }
    static func caption() -> UIFont { .preferredFont(forTextStyle: .caption1) }
    static func footnote() -> UIFont { .preferredFont(forTextStyle: .footnote) }
}
