import Foundation

final class CustomDateFormatter {
    static let dateFormatter: DateFormatter = {
         let df = DateFormatter()
         df.dateFormat = "dd.MM.yy"
         return df
     }()
}
