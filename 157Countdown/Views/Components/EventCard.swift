//
//  EventCard.swift
//  157Countdown
//

import SwiftUI

struct EventCard: View {
    let event: Event
    @ObservedObject var viewModel: CountdownViewModel

    private var dayLabel: String {
        let n = abs(event.daysLeft)
        if n == 1 { return "day" }
        return "days"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: event.displayIcon(customTags: viewModel.customTags))
                    .foregroundStyle(Color.countdownAccent)
                    .font(.title2)
                    .symbolRenderingMode(.hierarchical)

                Spacer()

                if event.isFavorite {
                    Image(systemName: "star.fill")
                        .foregroundStyle(
                            LinearGradient(
                                colors: [Color.countdownAccent, CountdownDesign.accentGlow],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .font(.caption)
                }
            }

            Text(event.title)
                .font(.headline)
                .foregroundStyle(.black)
                .lineLimit(1)

            Text(event.formattedDate)
                .font(.caption)
                .foregroundStyle(.secondary)

            VStack {
                if event.isPast {
                    Text(event.statusText)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    Group {
                        if event.daysLeft <= 3 {
                            Text("\(event.daysLeft)")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [CountdownDesign.accentGlow, Color.countdownAccent],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        } else {
                            Text("\(event.daysLeft)")
                                .font(.system(size: 32, weight: .bold))
                                .foregroundStyle(.black)
                        }
                    }

                    Text(dayLabel)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.vertical, 4)
        }
        .padding()
        .frame(width: 140, height: 160)
        .countdownCardChrome(cornerRadius: 18)
    }
}
