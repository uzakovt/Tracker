import Foundation
import CoreData



@objc(TrackerCategoryCoreData)
public class TrackerCategoryCoreData: NSManagedObject {}


extension TrackerCategoryCoreData {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<TrackerCategoryCoreData> {
        NSFetchRequest<TrackerCategoryCoreData>(entityName: "TrackerCategoryCoreData")
    }

    @NSManaged public var title: String?
    @NSManaged public var trackersForCategory: NSSet?
}

// Generated accessors
extension TrackerCategoryCoreData {
    @objc(addTrackersForCategoryObject:)
    @NSManaged public func addToTrackersForCategory(_ value: TrackerCoreData)
    @objc(removeTrackersForCategoryObject:)
    @NSManaged public func removeFromTrackersForCategory(_ value: TrackerCoreData)
    @objc(addTrackersForCategory:)
    @NSManaged public func addToTrackersForCategory(_ values: NSSet)
    @objc(removeTrackersForCategory:)
    @NSManaged public func removeFromTrackersForCategory(_ values: NSSet)
}

extension TrackerCategoryCoreData: Identifiable {}

