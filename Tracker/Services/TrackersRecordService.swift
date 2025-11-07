import UIKit

final class TrackersRecordService {
    
    //MARK: - Variables
    static let shared = TrackersRecordService()
    private init() {}

    var completedTrackers: [TrackerRecord] = []
    
    //MARK: - Methods
    func changeCompletionState(for tracker: TrackerRecord, state: Bool) {
        if state {
            completedTrackers.append(tracker)
        } else {
            completedTrackers.removeAll { record in
                let isSameDay = Calendar.current.isDate(record.date, inSameDayAs: tracker.date)
                return record.trackerId == tracker.trackerId && isSameDay
            }
        }
    }
}
