import UIKit

enum BottomSheet {
    static func configure(_ viewController: UIViewController, detents: [UISheetPresentationController.Detent] = [.medium()]) {
        viewController.modalPresentationStyle = .pageSheet
        if let sheet = viewController.sheetPresentationController {
            sheet.detents = detents
            sheet.prefersGrabberVisible = true
            sheet.preferredCornerRadius = 20
        }
    }
}
