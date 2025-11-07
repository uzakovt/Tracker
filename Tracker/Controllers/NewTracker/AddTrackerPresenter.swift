import UIKit

protocol AddTrackerPresenterDelegate: AnyObject {
    func changeAddButtonState(state: Bool)
    func changeTitleErrorState(isHidden: Bool)
    func presentAsSheet(_ vc: UIViewController)
    func reloadRows(at: [IndexPath], animation: UITableView.RowAnimation)
}

final class AddTrackerPresenter {

    // MARK: - Variables
    weak var delegate: AddTrackerPresenterDelegate?
    private let coreDataService = CoreDataService.shared
    private var canBeCreated: Bool = false
    private var selectedDays: [WeekDays] = [] {
        didSet {
            checkIfCanBeCreated()
        }
    }
    var trackerTitle: String = "" {
        didSet {
            checkIfCanBeCreated()
        }
    }
    var trackerEmoji: String = "" {
        didSet {
            checkIfCanBeCreated()
        }
    }

    var trackerColor: UIColor = .clear {
        didSet {
            checkIfCanBeCreated()
        }
    }

    // MARK: Methods
    func trackerCanceled() {
        trackerColor = .clear
        trackerEmoji = ""
        trackerTitle = ""
        selectedDays.removeAll()
    }

    func createTracker() {
        let tracker = Tracker(
            id: UUID(),
            title: trackerTitle,
            color: trackerColor,
            emoji: trackerEmoji,
            schedule: selectedDays
        )
        let category = TrackerCategory(
            title: "Категория по умолчанию",
            trackers: []
        )
        coreDataService.addTracker(tracker: tracker, category: category)
    }

    private func checkIfCanBeCreated() {
        let state =
            !trackerTitle.isEmpty && !selectedDays.isEmpty
            && trackerColor != .clear
            && !trackerEmoji.isEmpty
        delegate?.changeAddButtonState(state: state)
    }
}

// MARK: TextFieldCellDelegate
extension AddTrackerPresenter: TextFieldCellDelegate {
    func setTrackerTitle(_ title: String) {
        trackerTitle = title
    }
    func changeIncreasedLimitErrorState(for state: Bool) {
        delegate?.changeTitleErrorState(isHidden: state)
    }
}

// MARK: AddTrackerControllerProtocol
extension AddTrackerPresenter: AddTrackerControllerProtocol {
    func presentScheduleVC(indexPath: IndexPath) {
        let vc = TrackerScheduleViewController(
            initialSelection: selectedDays
        )
        vc.onDone = { [weak self] days in
            guard let self else { return }
            self.selectedDays = days
            self.delegate?.reloadRows(at: [indexPath], animation: .automatic)
        }
        delegate?.presentAsSheet(vc)
    }

    func scheduleSummary() -> String? {
        guard !selectedDays.isEmpty else { return nil }
        if selectedDays.count == 7 { return "Каждый день" }
        return selectedDays.map { day in day.short }.joined(separator: ", ")
    }
}
// MARK: ColorsGridDelegate
extension AddTrackerPresenter: ColorsGridDelegate {
    func setColor(_ color: UIColor) {
        trackerColor = color
    }
}
// MARK: EmojisGridDelegate
extension AddTrackerPresenter: EmojisGridDelegate {
    func setEmoji(_ emoji: String) {
        trackerEmoji = emoji
    }
}
