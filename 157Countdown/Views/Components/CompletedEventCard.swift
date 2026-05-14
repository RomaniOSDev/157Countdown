//
//  CompletedEventCard.swift
//  157Countdown
//

import SwiftUI

struct CompletedEventCard: View {
    let event: CompletedEvent

    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.countdownAccent.opacity(0.35),
                                Color.countdownAccent.opacity(0.08)
                            ],
                            center: .center,
                            startRadius: 2,
                            endRadius: 24
                        )
                    )
                    .frame(width: 44, height: 44)

                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(
                        LinearGradient(
                            colors: [CountdownDesign.accentGlow, Color.countdownAccent],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .font(.title2)
            }

            VStack(alignment: .leading) {
                Text(event.title)
                    .foregroundStyle(.black)
                    .font(.headline)

                Text(formattedDate(event.date))
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Text("Completed: \(formattedShortDate(event.completedDate))")
                    .font(.caption2)
                    .foregroundStyle(Color.countdownAccent)
            }

            Spacer()

            Image(systemName: "archivebox.fill")
                .foregroundStyle(.secondary)
        }
        .padding()
        .countdownCardChrome(cornerRadius: 14)
    }
}
