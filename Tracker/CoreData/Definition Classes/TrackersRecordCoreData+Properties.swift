
import Foundation
import CoreData



@objc(TrackerRecordCoreData)
public class TrackerRecordCoreData: NSManagedObject {}


extension TrackerRecordCoreData {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<TrackerRecordCoreData> {
        NSFetchRequest<TrackerRecordCoreData>(entityName: "TrackerRecordCoreData")
    }

    @NSManaged public var date: Date?
    @NSManaged public var tracker: TrackerCoreData?
}



extension TrackerRecordCoreData: Identifiable {}

