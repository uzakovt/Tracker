import Foundation

final class TrackersListService {
    // MARK: - Variables
    static let shared = TrackersListService()
    var categories = TrackerCategory.mockCategories
    
    // MARK: - Initialization
    private init(){}
    
    // MARK: - Methods
    func addTrackerInCategory(trackerCategory: TrackerCategory) {
        categories.append(trackerCategory)
    }
}
