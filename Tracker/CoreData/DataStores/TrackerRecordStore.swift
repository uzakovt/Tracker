import CoreData
import Foundation

final class TrackerRecordStore {
    
    // MARK: - Methods
    func isCompleted(
        context: NSManagedObjectContext,
        trackerID: UUID,
        date: Date
    ) throws -> Bool {
        guard let dateConverted = date.onlyDate as? NSDate else { return false }
        let fetchRequest = TrackerRecordCoreData.fetchRequest()
        fetchRequest.predicate = NSPredicate(
            format: "date == %@ AND tracker.id == %@",
            dateConverted,
            trackerID as CVarArg
        )
        fetchRequest.fetchLimit = 1
        fetchRequest.includesSubentities = true
        fetchRequest.resultType = .countResultType

        let count = try context.count(for: fetchRequest)
        return count > 0
    }
    func addRecord(context: NSManagedObjectContext, record: TrackerRecord)
        throws
    {
        try performSync(context: context) { context in
            Result {
                // Fetch the tracker by ID
                let request: NSFetchRequest<TrackerCoreData> =
                    TrackerCoreData.fetchRequest()
                request.predicate = NSPredicate(
                    format: "id == %@",
                    record.trackerId as CVarArg
                )
                request.fetchLimit = 1
                let trackerCD = try? context.fetch(request).first
                guard trackerCD != nil else {
                    print("CANT FIND THE TRACKER")
                    return
                }

                // Create record
                let recordCD = TrackerRecordCoreData(context: context)
                recordCD.tracker = trackerCD
                recordCD.date = record.date.onlyDate
                trackerCD?.addToDates(recordCD)

                try context.save()
            }
        }
    }

    func deleteRecord(context: NSManagedObjectContext, record: TrackerRecord)
        throws
    {
        guard let dateConverted = record.date.onlyDate as? NSDate else {
            return
        }
        let fetchRequest = TrackerRecordCoreData.fetchRequest()
        fetchRequest.predicate = NSPredicate(
            format: "date == %@ AND tracker.id == %@",
            dateConverted,
            record.trackerId as CVarArg
        )
        guard let record = try? context.fetch(fetchRequest).first else {
            return
        }
        try performSync(context: context) { context in
            Result {
                context.delete(record)
                try context.save()
            }
        }
    }

    func convertToRecord(from recordCD: TrackerRecordCoreData) -> TrackerRecord?
    {
        guard let date = recordCD.date, let id = recordCD.tracker?.id else {
            return nil
        }
        return TrackerRecord(trackerId: id, date: date)

    }

    private func performSync<R>(
        context: NSManagedObjectContext,
        _ action: (NSManagedObjectContext) -> Result<R, Error>
    ) throws -> R {
        var result: Result<R, Error>!
        context.performAndWait { result = action(context) }
        return try result.get()
    }
}
