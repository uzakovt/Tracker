import Foundation

extension DateFormatter {
    static let trackerDate: DateFormatter = {
        let df = DateFormatter()
        df.dateFormat = "dd.mm.yy"
        return df
    }()
}
