import CoreData
import UIKit

protocol TrackerStoreProtocol {
    func addTracker(context: NSManagedObjectContext, tracker: Tracker, category: TrackerCategory) throws
    func deleteTracker(context: NSManagedObjectContext, tracker: TrackerCoreData) throws
    func convertToTracker(from tracker: TrackerCoreData) -> Tracker?
}

final class TrackerStore: NSObject, TrackerStoreProtocol {

    // MARK: - Weekday mask helper
    private func mask(for days: [WeekDays]) -> Int32 {
        days.reduce(Int32(0)) { acc, d in
            let bit = Int32(1 << (max(1, min(7, d.rawValue)) - 1))
            return acc | bit
        }
    }
    
    // MARK: - Methods
    func addTracker(context: NSManagedObjectContext, tracker: Tracker, category: TrackerCategory) throws {
        try performSync(context: context) { context in
            Result {
                // Find or create category
                let request: NSFetchRequest<TrackerCategoryCoreData> = TrackerCategoryCoreData.fetchRequest()
                request.predicate = NSPredicate(
                    format: "%K == %@",
                    #keyPath(TrackerCategoryCoreData.title),
                    category.title
                )
                var categoryCD = try? context.fetch(request).first
                if categoryCD == nil {
                    let newCategoryCD = TrackerCategoryCoreData(context: context)
                    newCategoryCD.title = category.title
                    categoryCD = newCategoryCD
                }

                // Create tracker
                let trackerCD = TrackerCoreData(context: context)
                trackerCD.id = tracker.id
                trackerCD.title = tracker.title
                trackerCD.emoji = tracker.emoji
                trackerCD.color = tracker.color

                // Keep transformable for UI/state, but drive queries with mask
                trackerCD.schedule = tracker.schedule as NSArray
                trackerCD.scheduleMask = mask(for: tracker.schedule)

                // Relationship (must mutate the set!)
                trackerCD.category = categoryCD
                categoryCD?.addToTrackersForCategory(trackerCD)

                try context.save()
            }
        }
    }

    func deleteTracker(context: NSManagedObjectContext, tracker: TrackerCoreData) throws {
        try performSync(context: context) { context in
            Result {
                context.delete(tracker)
                try context.save()
            }
        }
    }

    func convertToTracker(from trackerCD: TrackerCoreData) -> Tracker? {
        guard let id = trackerCD.id,
              let title = trackerCD.title,
              let emoji = trackerCD.emoji,
              let color = trackerCD.color as? UIColor,
              let schedule = trackerCD.schedule as? [WeekDays]
        else { return nil }
        return Tracker(id: id, title: title, color: color, emoji: emoji, schedule: schedule)
    }

    private func performSync<R>(context: NSManagedObjectContext , _ action: (NSManagedObjectContext) -> Result<R, Error>) throws -> R {
        var result: Result<R, Error>!
        context.performAndWait { result = action(context) }
        return try result.get()
    }
}
