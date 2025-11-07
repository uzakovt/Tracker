import Foundation

@objc(DaysValueTransformer)
final class DaysValueTransformer: ValueTransformer {
    static let name = NSValueTransformerName("DaysValueTransformer")

    override class func transformedValueClass() -> AnyClass { NSData.self }
    override class func allowsReverseTransformation() -> Bool { true }

    // Store as JSON — robust vs enum changes
    override func transformedValue(_ value: Any?) -> Any? {
        guard let days = value as? [WeekDays] else { return Data() as NSData }
        let raw = days.map { $0.rawValue }
        return (try? JSONEncoder().encode(raw)) as NSData?
    }

    // Accept both new [Int] and legacy [WeekDays] payloads
    override func reverseTransformedValue(_ value: Any?) -> Any? {
        guard let data = (value as? Data) ?? (value as? NSData as Data?) else { return [] as [WeekDays] }
        if let raw = try? JSONDecoder().decode([Int].self, from: data) {
            return raw.compactMap(WeekDays.init(rawValue:))
        }
        if let days = try? JSONDecoder().decode([WeekDays].self, from: data) {
            return days
        }
        return [] as [WeekDays]
    }

    static func register() {
        ValueTransformer.setValueTransformer(DaysValueTransformer(), forName: name)
    }
}
