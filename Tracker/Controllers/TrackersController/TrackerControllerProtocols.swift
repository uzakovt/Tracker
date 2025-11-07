import Foundation

protocol TrackersControllerProtocol: AnyObject {
    func getSelectedDate() -> Date

}
protocol TrackersCollectionViewHelperProtocol {
    func filterCategories(with date: Date, searchText: String) -> Int
}

protocol TrackerCellDelegate: AnyObject {
    func changeTrackerCompletionState(
        for tracker: UUID, to state: Bool, indexPath: IndexPath
    )
}
