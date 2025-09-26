import Foundation

final class TrackersListService {
    static let shared = TrackersListService()
    private init(){}
    var categories = MockData.shared.mockCategories
    func addTrackerInCategory(trackerCategory: TrackerCategory) {
        categories.append(trackerCategory)
    }
}
