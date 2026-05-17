import Combine
import Foundation

extension Publisher {
    func assignToSubject<Root: AnyObject>(
        _ keyPath: ReferenceWritableKeyPath<Root, Output>,
        on object: Root
    ) -> AnyCancellable where Failure == Never {
        receive(on: DispatchQueue.main)
            .sink { [weak object] value in
                object?[keyPath: keyPath] = value
            }
    }
}
