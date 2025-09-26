import Foundation

final class MockData {
    static let shared = MockData()
    private init() {}
    let mockCategories: [TrackerCategory] = [
        TrackerCategory(
            title: "Домашние дела",
            trackers: [
                Tracker(
                    id: UUID(), title: "Полив растений", color: .green,
                    emoji: "🍄",
                    schedule: [
                        WeekDays.monday, WeekDays.wednesday, WeekDays.friday,
                    ]),
                Tracker(
                    id: UUID(), title: "Уборка комнаты", color: .magenta,
                    emoji: "🍅",
                    schedule: [
                        WeekDays.monday, WeekDays.thursday,
                    ]),
                Tracker(
                    id: UUID(), title: "Стирка (длинное название для теста)", color: .cyan, emoji: "🍏",
                    schedule: [
                        WeekDays.saturday
                    ]),
            ]),

        TrackerCategory(
            title: "Учёба",
            trackers: [
                Tracker(
                    id: UUID(), title: "Чтение книги", color: .systemMint,
                    emoji: "🥬",
                    schedule: [
                        WeekDays.monday, WeekDays.tuesday, WeekDays.wednesday,
                        WeekDays.thursday,
                    ]),
                Tracker(
                    id: UUID(), title: "Поход в библиотеку", color: .systemYellow,
                    emoji: "🌶️",
                    schedule: [
                        WeekDays.friday
                    ]),
            ]),
        TrackerCategory(
            title: "Другое",
            trackers: [
                Tracker(
                    id: UUID(), title: "Играть в CS2", color: .systemMint,
                    emoji: "🍒",
                    schedule: [
                        WeekDays.saturday, WeekDays.sunday,
                    ])
            ]),
    ]
}
