import Foundation

protocol TrackersControllerProtocol: AnyObject {
    func checkIfTrackerCompletedOnDate(for trackerId: UUID) -> Bool
    func getSelectedDate() -> Date

}
protocol TrackersCollectionViewHelperProtocol {
    func filterCategories(with date: Date, searchText: String) -> Bool
    func reloadData() -> Bool
}

protocol TrackerCellDelegate: AnyObject {
    func changeTrackerCompletionState(
        for tracker: UUID, to state: Bool, indexPath: IndexPath
    )
}
