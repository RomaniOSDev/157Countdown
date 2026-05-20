//
//  Event.swift
//  157Countdown
//

import Foundation

struct Event: Identifiable, Codable, Hashable {
    let id: UUID
    var title: String
    var date: Date
    var category: EventCategory
    /// Optional user-defined tag; takes precedence over `category` in UI and filters.
    var customTagId: UUID?
    var notes: String?
    var location: String?
    var reminder: ReminderType
    var customReminderDays: Int?
    var imageName: String?
    var isFavorite: Bool
    let createdAt: Date

    var daysLeft: Int {
        let calendar = Calendar.current
        let startOfToday = calendar.startOfDay(for: Date())
        let startOfEvent = calendar.startOfDay(for: date)
        let components = calendar.dateComponents([.day], from: startOfToday, to: startOfEvent)
        return components.day ?? 0
    }

    var isPast: Bool {
        daysLeft < 0
    }

    var isToday: Bool {
        daysLeft == 0
    }

    var statusText: String {
        if isPast {
            let absDays = abs(daysLeft)
            if absDays == 1 { return "Ended 1 day ago" }
            return "Ended \(absDays) days ago"
        } else if isToday {
            return "Today!"
        } else {
            if daysLeft == 1 { return "1 day left" }
            return "\(daysLeft) days left"
        }
    }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy"
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: date)
    }

    var formattedDateTime: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd MMMM yyyy, HH:mm"
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: date)
    }
}
