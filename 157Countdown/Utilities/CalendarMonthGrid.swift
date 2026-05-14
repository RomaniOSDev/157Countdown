//
//  CalendarMonthGrid.swift
//  157Countdown
//

import Foundation

enum CalendarMonthGrid {
    private static var mondayFirstCalendar: Calendar {
        var cal = Calendar.current
        cal.firstWeekday = 2
        return cal
    }

    static func days(forMonthContaining anchor: Date) -> [Date?] {
        let cal = mondayFirstCalendar
        let comps = cal.dateComponents([.year, .month], from: anchor)
        guard let startOfMonth = cal.date(from: comps),
              let range = cal.range(of: .day, in: .month, for: startOfMonth) else { return [] }

        let weekday = cal.component(.weekday, from: startOfMonth)
        let leading = (weekday + 5) % 7

        var days: [Date?] = Array(repeating: nil, count: leading)
        for day in range {
            if let date = cal.date(byAdding: .day, value: day - 1, to: startOfMonth) {
                days.append(date)
            }
        }
        while days.count % 7 != 0 {
            days.append(nil)
        }
        return days
    }

    static func monthYearString(for date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "LLLL yyyy"
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: date).capitalized
    }

    static func startOfMonth(for date: Date) -> Date {
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month], from: date)
        return cal.date(from: comps) ?? date
    }

    static func shiftMonth(_ anchor: Date, delta: Int) -> Date {
        Calendar.current.date(byAdding: .month, value: delta, to: startOfMonth(for: anchor)) ?? anchor
    }
}
