//
//  ReminderType.swift
//  157Countdown
//

import Foundation

enum ReminderType: String, CaseIterable, Codable {
    case none = "No reminder"
    case onDay = "On the day"
    case dayBefore = "1 day before"
    case weekBefore = "1 week before"
    case monthBefore = "1 month before"
    case custom = "Custom"

    var daysBefore: Int? {
        switch self {
        case .onDay: return 0
        case .dayBefore: return 1
        case .weekBefore: return 7
        case .monthBefore: return 30
        default: return nil
        }
    }
}
