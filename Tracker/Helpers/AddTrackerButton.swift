import UIKit

final class AddTrackerButton: UIButton {
    override public var isEnabled: Bool {
        didSet {
            if self.isEnabled {
                self.setTitleColor(.white, for: .normal)
                self.backgroundColor = .black
            } else {
                self.setTitleColor(.white, for: .disabled)
                self.backgroundColor = .gray
            }
        }
    }
}
