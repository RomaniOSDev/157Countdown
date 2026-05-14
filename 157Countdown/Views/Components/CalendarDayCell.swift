//
//  CalendarDayCell.swift
//  157Countdown
//

import SwiftUI

struct CalendarDayCell: View {
    let date: Date
    let hasEvent: Bool
    let eventCount: Int

    private var calendar: Calendar { Calendar.current }

    var body: some View {
        VStack(spacing: 3) {
            Text("\(calendar.component(.day, from: date))")
                .font(.caption.weight(hasEvent ? .bold : .regular))
                .foregroundStyle(hasEvent ? Color.countdownAccent : Color.black)

            if hasEvent {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [CountdownDesign.accentGlow, Color.countdownAccent],
                            center: .center,
                            startRadius: 0,
                            endRadius: 3
                        )
                    )
                    .frame(width: 5, height: 5)
                    .shadow(color: Color.countdownAccent.opacity(0.45), radius: 3, y: 1)
            }

            if eventCount > 1 {
                Text("\(eventCount)")
                    .font(.caption2.weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 6)
        .padding(.horizontal, 2)
        .background {
            if hasEvent {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.countdownAccent.opacity(0.08))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.countdownAccent.opacity(0.22), lineWidth: 1)
                    )
                    .countdownShadowSoft()
            }
        }
    }
}
