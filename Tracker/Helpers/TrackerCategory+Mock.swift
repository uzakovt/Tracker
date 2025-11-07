import UIKit

extension TrackerCategory {
    static var mockCategories: [TrackerCategory] = [
        TrackerCategory(
            title: "Домашние дела",
            trackers: [
                Tracker(
                    id: UUID(), title: "Полив растений", color: .CS_01,
                    emoji: "🍄",
                    schedule: [
                        WeekDays.monday, WeekDays.wednesday, WeekDays.friday,
                    ]),
                Tracker(
                    id: UUID(), title: "Уборка комнаты", color: .CS_02,
                    emoji: "🍅",
                    schedule: [
                        WeekDays.monday, WeekDays.thursday,
                    ]),
                Tracker(
                    id: UUID(), title: "Стирка (длинное название для теста)", color: .CS_03, emoji: "🍏",
                    schedule: [
                        WeekDays.saturday
                    ]),
            ]),
        
        TrackerCategory(
            title: "Учёба",
            trackers: [
                Tracker(
                    id: UUID(), title: "Чтение книги", color: .CS_04,
                    emoji: "🥬",
                    schedule: [
                        WeekDays.monday, WeekDays.tuesday, WeekDays.wednesday,
                        WeekDays.thursday,
                    ]),
                Tracker(
                    id: UUID(), title: "Поход в библиотеку", color: .CS_05,
                    emoji: "🌶️",
                    schedule: [
                        WeekDays.friday
                    ]),
            ]),
        TrackerCategory(
            title: "Другое",
            trackers: [
                Tracker(
                    id: UUID(), title: "Играть в CS2", color: .CS_07,
                    emoji: "🍒",
                    schedule: [
                        WeekDays.saturday, WeekDays.sunday,
                    ])
            ]),
    ]
}
