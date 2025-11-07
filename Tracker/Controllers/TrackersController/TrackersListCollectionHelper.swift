import UIKit

final class TrackersListCollectionHelper: NSObject, UICollectionViewDataSource,
    UICollectionViewDelegateFlowLayout, TrackersCollectionViewHelperProtocol
{

    // MARK: - Vars
    var categories: [TrackerCategory] = []
    var visibleCategories: [TrackerCategory] = []
    weak var view: TrackersControllerProtocol?
    var coreDataService: CoreDataService?

    // MARK: - UICollectionViewDataSource
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return coreDataService?.numberOfSections ?? 0
    }

    func collectionView(
        _ collectionView: UICollectionView,
        numberOfItemsInSection section: Int
    ) -> Int {
        return coreDataService?.numberOfItemsInSection(section) ?? 0
    }

    func collectionView(
        _ collectionView: UICollectionView,
        cellForItemAt indexPath: IndexPath
    ) -> UICollectionViewCell {
        guard
            let cell = collectionView.dequeueReusableCell(
                withReuseIdentifier: TrackerCollectionViewCell.identifier,
                for: indexPath
            ) as? TrackerCollectionViewCell,
            let selectedDate = view?.getSelectedDate()
        else { return UICollectionViewCell() }

        guard let tracker = coreDataService?.getTracker(at: indexPath) else {
            return cell
        }

        cell.delegate = view as? TrackerCellDelegate

        guard
            let isCompletedToday = coreDataService?.getIfTrackerIsCompleted(
                trackerID: tracker.id,
                date: selectedDate
            ),
            let completedDays = coreDataService?.getCountOfCompletedDays(
                for: indexPath
            )
        else {
            print("CANT GET IF TRACKER IS COMPLETED ON CURRENT DATE")
            return cell
        }

        cell.configure(
            with: tracker,
            isCompletedToday: isCompletedToday,
            indexPath: indexPath,
            completedDays: completedDays,
            selectedDate: selectedDate
        )
        return cell
    }

    // MARK: - Headers
    func collectionView(
        _ collectionView: UICollectionView,
        viewForSupplementaryElementOfKind kind: String,
        at indexPath: IndexPath
    ) -> UICollectionReusableView {
        if kind == UICollectionView.elementKindSectionHeader {
            guard
                let view = collectionView.dequeueReusableSupplementaryView(
                    ofKind: UICollectionView.elementKindSectionHeader,
                    withReuseIdentifier: CategoryTitleSupplementaryView.id,
                    for: indexPath
                ) as? CategoryTitleSupplementaryView
            else {
                return UICollectionReusableView()
            }
            let title = coreDataService?.getTitleForSection(
                section: indexPath.section
            )
            view.configure(with: title ?? "")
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

    // MARK: - Layout
    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        sizeForItemAt indexPath: IndexPath
    ) -> CGSize {
        let paddingSide: CGFloat = 32.0
        let spacing: CGFloat = 10.0
        let cellCount: CGFloat = 2.0
        let availableWidth =
            collectionView.frame.width - paddingSide + (cellCount - 1.0)
            * spacing
        let cellWidth = availableWidth / cellCount - 10
        let height = cellWidth * 4 / 5
        return CGSize(width: cellWidth, height: height)
    }

    func collectionView(
        _ collectionView: UICollectionView,
        layout collectionViewLayout: UICollectionViewLayout,
        minimumInteritemSpacingForSectionAt section: Int
    ) -> CGFloat {
        10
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

    // MARK: - Filtering API
    func filterCategories(with date: Date, searchText: String) -> Int {
        let calendar = Calendar.current
        let weekDay = calendar.component(.weekday, from: date)
        guard let wd = WeekDays(rawValue: weekDay) else { return 0 }
        let fileteredText = searchText.lowercased().trimmingCharacters(
            in: .whitespacesAndNewlines
        )

        coreDataService?.setUpFiltersForTrackers(
            searchText: fileteredText,
            weekDay: wd
        )
        return coreDataService?.isTrackersFetchedResultsControllerEmpty ?? 0
    }
}
