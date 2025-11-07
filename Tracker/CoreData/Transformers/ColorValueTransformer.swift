import UIKit

final class ColorValueTransformer: ValueTransformer {

    // We transform to Data
    override class func transformedValueClass() -> AnyClass { NSData.self }

    // Allow reverse transformation
    override class func allowsReverseTransformation() -> Bool { true }

    // Transform UIColor -> Data using NSKeyedArchiver (UIColor supports NSSecureCoding)
    override func transformedValue(_ value: Any?) -> Any? {
        guard let color = value as? UIColor else { return nil }
        do {
            let data = try NSKeyedArchiver.archivedData(withRootObject: color, requiringSecureCoding: true)
            return data as NSData
        } catch {
            assertionFailure("Failed to archive UIColor: \(error)")
            return nil
        }
    }

    // Transform Data -> UIColor using NSKeyedUnarchiver
    override func reverseTransformedValue(_ value: Any?) -> Any? {
        guard let data = value as? Data ?? (value as? NSData) as Data? else { return nil }
        do {
            let object = try NSKeyedUnarchiver.unarchivedObject(ofClass: UIColor.self, from: data)
            return object
        } catch {
            assertionFailure("Failed to unarchive UIColor: \(error)")
            return nil
        }
    }

    static let name = NSValueTransformerName(String(describing: ColorValueTransformer.self))

    static func register() {
        ValueTransformer.setValueTransformer(ColorValueTransformer(), forName: name)
    }
}
