import CoreData
import UIKit

protocol CoreDataServiceDelegate: AnyObject {
    func didUpdateTrackers(_ update: TrackerStoreUpdate)
}

struct TrackerStoreUpdate {
    struct MovedIndexes: Hashable {
        let from: IndexPath
        let to: IndexPath
    }
    let insertedIndexes: [IndexPath]
    let deletedIndexes: [IndexPath]
    let updatedIndexes: [IndexPath]
    let movedIndexes: Set<MovedIndexes>
    let insertedSections: IndexSet
    let deletedSections: IndexSet
}

final class CoreDataService: NSObject {

    // MARK: - Singleton & Vars
    static let shared = CoreDataService()
    var context: NSManagedObjectContext?
    var backgroundContext: NSManagedObjectContext?
    let trackerStore: TrackerStore = TrackerStore()
    let trackerRecordStore: TrackerRecordStore = TrackerRecordStore()

    private var insertedIndexes: [IndexPath]?
    private var deletedIndexes: [IndexPath]?
    private var updatedIndexes: [IndexPath]?
    private var movedIndexes: Set<TrackerStoreUpdate.MovedIndexes>?
    private var insertedSections: IndexSet?
    private var deletedSections: IndexSet?
    weak var delegate: CoreDataServiceDelegate?

    // MARK: - Init
    private override init() {}

    // MARK: - Persistent Container
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "CoreDataModel")
        container.loadPersistentStores { _, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        return container
    }()

    // MARK: - FRC
    private lazy var trackersFetchedResultsController:
        NSFetchedResultsController<TrackerCoreData> = {
            guard let context else { fatalError("Context is not set") }
            let fetchRequest = NSFetchRequest<TrackerCoreData>(
                entityName: "TrackerCoreData"
            )
            fetchRequest.sortDescriptors = [
                NSSortDescriptor(key: "title", ascending: true)
            ]
            let frc = NSFetchedResultsController(
                fetchRequest: fetchRequest,
                managedObjectContext: context,
                sectionNameKeyPath: "category.title",
                cacheName: nil
            )
            frc.delegate = self
            try? frc.performFetch()
            return frc
        }()

    // MARK: - Lifecycle
    func initializeContainer() {
        self.context = persistentContainer.viewContext
        self.context?.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        self.context?.automaticallyMergesChangesFromParent = true

        self.backgroundContext = persistentContainer.newBackgroundContext()
        self.backgroundContext?.mergePolicy =
            NSMergeByPropertyObjectTrumpMergePolicy

        backfillScheduleMasksIfNeeded()
    }

    func setUpDelegate(_ delegate: CoreDataServiceDelegate) {
        self.delegate = delegate
    }

    func saveContext() {
        let context = self.context ?? persistentContainer.viewContext
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            let nserror = error as NSError
            fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
        }
    }
}

// MARK: - TrackerStore
extension CoreDataService {
    // - TrackerFetchedResultsContoller Public Queries
    func setUpFiltersForTrackers(searchText: String, weekDay: WeekDays) {
        let dayBit = 1 << (max(1, min(7, weekDay.rawValue)) - 1)
        var preds: [NSPredicate] = [
            NSPredicate(
                format: "(%K & %d) != 0",
                #keyPath(TrackerCoreData.scheduleMask),
                dayBit
            )
        ]
        if !searchText.isEmpty {
            preds.append(
                NSPredicate(
                    format: "%K CONTAINS[cd] %@",
                    #keyPath(TrackerCoreData.title),
                    searchText
                )
            )
        }
        trackersFetchedResultsController.fetchRequest.predicate =
            NSCompoundPredicate(andPredicateWithSubpredicates: preds)
        do {
            try trackersFetchedResultsController.performFetch()
        } catch {
            print("SetupFilterForTrackers failed: \(error)")
        }
    }

    var isTrackersFetchedResultsControllerEmpty: Int {
        return trackersFetchedResultsController.fetchedObjects?.count ?? 0
    }

    var numberOfSections: Int {
        return trackersFetchedResultsController.sections?.count ?? 0
    }

    func numberOfItemsInSection(_ section: Int) -> Int {
        return trackersFetchedResultsController.sections?[section]
            .numberOfObjects ?? 0
    }

    func getTrackerCD(at indexPath: IndexPath) -> TrackerCoreData? {
        return trackersFetchedResultsController.object(at: indexPath)
    }

    func getTracker(at: IndexPath) -> Tracker? {
        guard let trackerCD = getTrackerCD(at: at) else { return nil }
        return trackerStore.convertToTracker(from: trackerCD)
    }

    func getTitleForSection(section: Int) -> String {
        return trackersFetchedResultsController.sections?[section].name
            ?? "Категория по умолчанию"
    }

    func totalTrackersCount() -> Int {
        guard let context = self.context else { return 0 }
        let request: NSFetchRequest<TrackerCoreData> =
            TrackerCoreData.fetchRequest()
        request.includesSubentities = false
        request.predicate = nil
        do {
            let count = try context.count(for: request)
            return count
        } catch {
            print("Failed to count trackers: \(error)")
            return 0
        }
    }

    //  - TrackerStore Mutations
    func deleteTracker(at indexPath: IndexPath) {
        guard let context = self.context,
            let tracker = getTrackerCD(at: indexPath)
        else { return }
        do {
            try trackerStore.deleteTracker(context: context, tracker: tracker)
        } catch {
            print("Unable to delete Tracker: \(error)")
        }
    }

    func addTracker(tracker: Tracker, category: TrackerCategory) {
        guard let context = self.context else { return }
        do {
            try trackerStore.addTracker(
                context: context,
                tracker: tracker,
                category: category
            )
        } catch {
            print("Unable to add Tracker: \(error)")
        }
    }

    // - Data Migration Helper
    private func backfillScheduleMasksIfNeeded() {
        guard let ctx = context else { return }
        let fr: NSFetchRequest<TrackerCoreData> = TrackerCoreData.fetchRequest()
        fr.predicate = NSPredicate(
            format: "%K == 0",
            #keyPath(TrackerCoreData.scheduleMask)
        )
        do {
            let rows = try ctx.fetch(fr)
            guard !rows.isEmpty else { return }
            for row in rows {
                if let days = row.schedule as? [WeekDays], !days.isEmpty {
                    let mask: Int32 = days.reduce(0) { acc, d in
                        let bit = Int32(1 << (max(1, min(7, d.rawValue)) - 1))
                        return acc | bit
                    }
                    row.scheduleMask = mask
                }
            }
            if ctx.hasChanges { try ctx.save() }
        } catch {
            print("Backfill scheduleMask failed: \(error)")
        }
    }
}

// MARK: - TrackerRecordStore
extension CoreDataService {
    func getCountOfCompletedDays(for indexPath: IndexPath) -> Int {
        guard let trackerCD = getTrackerCD(at: indexPath) else { return 0 }
        return trackerCD.dates?.count ?? 0
    }
    func getIfTrackerIsCompleted(trackerID: UUID, date: Date) -> Bool {
        guard let context = self.context else { return false }
        do {
            let isCompleted = try trackerRecordStore.isCompleted(
                context: context,
                trackerID: trackerID,
                date: date
            )
            return isCompleted
        } catch {
            print("UNABLE TO CHECK IF TRACKER COMPLETED ON DATE")
            return false
            // TODO: - HANDLE THE ERROR
        }
    }
    func addRecord(trackerID: UUID, date: Date) {
        guard let context = self.context else { return }
        do {
            try trackerRecordStore.addRecord(
                context: context,
                record: .init(trackerId: trackerID, date: date)
            )
        } catch {
            print("UNABLE TO ADD TRACKER RECORD")
            return
        }
    }
    func removeRecord(trackerID: UUID, date: Date) {
        guard let context = self.context else { return }
        do {
            try trackerRecordStore.deleteRecord(
                context: context,
                record: .init(trackerId: trackerID, date: date)
            )
        } catch {
            print("UNABLE TO DELETE TRACKER RECORD")
            return
        }
    }
}

// MARK: - TrackersNSFetchedResultsControllerDelegate
extension CoreDataService: NSFetchedResultsControllerDelegate {
    func controllerWillChangeContent(
        _ controller: NSFetchedResultsController<NSFetchRequestResult>
    ) {
        insertedIndexes = []
        deletedIndexes = []
        updatedIndexes = []
        movedIndexes = []
        insertedSections = IndexSet()
        deletedSections = IndexSet()
    }

    func controllerDidChangeContent(
        _ controller: NSFetchedResultsController<NSFetchRequestResult>
    ) {
        let update = TrackerStoreUpdate(
            insertedIndexes: insertedIndexes ?? [],
            deletedIndexes: deletedIndexes ?? [],
            updatedIndexes: updatedIndexes ?? [],
            movedIndexes: movedIndexes ?? [],
            insertedSections: insertedSections ?? [],
            deletedSections: deletedSections ?? []
        )
        DispatchQueue.main.async { [weak self] in
            guard let self else { return }
            self.delegate?.didUpdateTrackers(update)
        }
        insertedIndexes = nil
        deletedIndexes = nil
        updatedIndexes = nil
    }

    func controller(
        _ controller: NSFetchedResultsController<any NSFetchRequestResult>,
        didChange sectionInfo: any NSFetchedResultsSectionInfo,
        atSectionIndex sectionIndex: Int,
        for type: NSFetchedResultsChangeType
    ) {
        switch type {
        case .delete: deletedSections?.insert(sectionIndex)
        case .insert: insertedSections?.insert(sectionIndex)
        default: break
        }
    }

    func controller(
        _ controller: NSFetchedResultsController<NSFetchRequestResult>,
        didChange anObject: Any,
        at indexPath: IndexPath?,
        for type: NSFetchedResultsChangeType,
        newIndexPath: IndexPath?
    ) {
        switch type {
        case .insert:
            if let new = newIndexPath { insertedIndexes?.append(new) }
        case .delete:
            if let old = indexPath { deletedIndexes?.append(old) }
        case .update:
            if let idx = indexPath { updatedIndexes?.append(idx) }
        case .move:
            if let old = indexPath, let new = newIndexPath {
                movedIndexes?.insert(.init(from: old, to: new))
            }
        @unknown default: break
        }
    }
}
