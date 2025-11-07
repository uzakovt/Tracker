import Foundation
import CoreData

@objc(TrackerCoreData)
public class TrackerCoreData: NSManagedObject {}

extension TrackerCoreData {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<TrackerCoreData> {
        NSFetchRequest<TrackerCoreData>(entityName: "TrackerCoreData")
    }

    // Attributes
    @NSManaged public var id: UUID?
    @NSManaged public var title: String?
    @NSManaged public var emoji: String?
    // Keep transformables as NSObject? to avoid type redeclarations
    @NSManaged public var color: NSObject?      // UIColor stored as Transformable
    @NSManaged public var schedule: NSObject?   // [WeekDays] via DaysValueTransformer
    @NSManaged public var scheduleMask: Int32   // NEW bitmask

    // Relationships
    @NSManaged public var category: TrackerCategoryCoreData?
    @NSManaged public var dates: NSSet?
}

extension TrackerCoreData {
    @objc(addDatesObject:)
    @NSManaged public func addToDates(_ value: TrackerRecordCoreData)

    @objc(removeDatesObject:)
    @NSManaged public func removeFromDates(_ value: TrackerRecordCoreData)

    @objc(addDates:)
    @NSManaged public func addToDates(_ values: NSSet)

    @objc(removeDates:)
    @NSManaged public func removeFromDates(_ values: NSSet)
}

extension TrackerCoreData: Identifiable {}
