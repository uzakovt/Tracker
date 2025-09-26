import UIKit

final class TrackersListCollectionHelper: NSObject, UICollectionViewDataSource,
    UICollectionViewDelegateFlowLayout, TrackersCollectionViewHelperProtocol
{
    //MARK: - Variables
    var categories: [TrackerCategory] = []
    var visibleCategories: [TrackerCategory] = []
    weak var view: TrackersControllerProtocol?
    private let trackersRecordService: TrackersRecordService =
        TrackersRecordService.shared

    //MARK: - UICollectionViewDataSource, UICollectionViewDelegateFlowLayout
    func collectionView(
        _ collectionView: UICollectionView, numberOfItemsInSection section: Int
    ) -> Int {
        return visibleCategories[section].trackers.count
    }

    func collectionView(
        _ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        let tracker = visibleCategories[indexPath.section].trackers[
            indexPath.row]
        guard
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: TrackerCollectionViewCell.identifier,
                for: indexPath) as? TrackerCollectionViewCell,
            let isCompleted = view?.checkIfTrackerCompletedOnDate(
                for: tracker.id),
            let selectedDate = view?.getSelectedDate()
        else {
            return UICollectionViewCell()
        }
        
        cell.delegate = view as? TrackerCellDelegate
        
        let completedDays = trackersRecordService.completedTrackers.filter {
            record in
            record.trackerId == tracker.id
        }.count
        cell.configure(
            with: tracker, isCompletedToday: isCompleted, indexPath: indexPath,
            completedDays: completedDays, selectedDate: selectedDate)
        return cell
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        visibleCategories.count
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let paddingSide: CGFloat = 32.0
        let spacing: CGFloat = 10.0
        let cellCount: CGFloat = 2.0
        let availableWidth: CGFloat =
            collectionView.frame.width - CGFloat(paddingSide)
            + (cellCount - 1.0) * spacing
        let cellWidth = availableWidth / cellCount - 10
        let height = cellWidth * 4 / 5

        return CGSize(
            width: cellWidth,
            height: height)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        return 10
    }
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumLineSpacingForSectionAt section: Int
    ) -> CGFloat {
        8
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        insetForSectionAt section: Int
    ) -> UIEdgeInsets {
        UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16)
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath
    ) -> UICollectionReusableView {
        if kind == UICollectionView.elementKindSectionHeader {
            guard
                let view = collectionView.dequeueReusableSupplementaryView(
                    ofKind: UICollectionView.elementKindSectionHeader,
                    withReuseIdentifier: CategoryTitleSupplementaryView.id,
                    for: indexPath) as? CategoryTitleSupplementaryView
            else {
                print(
                    "TrackerCollectionViewHelper/ viewForSupplementaryElementOfKind : - Unable to identify the type of supplementary view"
                )
                return UICollectionReusableView()
            }
            view.configure(with: visibleCategories[indexPath.section].title)
            return view
        } else {
            return UICollectionReusableView()
        }
    }
    
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        referenceSizeForHeaderInSection section: Int
    ) -> CGSize {
        return CGSize(width: collectionView.bounds.width, height: 30)
    }

    //MARK: - TrackersCollectionViewHelperProtocol Methods
    func filterCategories(with date: Date, searchText: String) -> Bool {
        let calendar = Calendar.current
        let weekDay = calendar.component(.weekday, from: date)
        let filetText = searchText.lowercased()
        visibleCategories = categories.compactMap { category in
            let trackers = category.trackers.filter { tracker in
                tracker.schedule.contains { wd in
                    wd.rawValue == weekDay
                }
                    && (filetText.isEmpty
                        || tracker.title.lowercased().contains(filetText))
            }
            if trackers.isEmpty {
                return nil
            }

            return TrackerCategory(title: category.title, trackers: trackers)
        }
        return !visibleCategories.isEmpty
    }
    
    func reloadData() -> Bool {
        categories = TrackersListService.shared.categories
        return !categories.isEmpty
    }
}
