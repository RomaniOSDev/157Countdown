//
//  MiniEventCard.swift
//  157Countdown
//

import SwiftUI

struct MiniEventCard: View {
    let event: Event
    var viewModel: CountdownViewModel

    var body: some View {
        HStack {
            Image(systemName: event.displayIcon(customTags: viewModel.customTags))
                .foregroundStyle(Color.countdownAccent)
                .font(.title3)

            Text(event.title)
                .foregroundStyle(.black)
                .font(.headline)

            Spacer()

            if event.isToday {
                Text("Today!")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [CountdownDesign.accentGlow, Color.countdownAccent],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            } else if event.isPast {
                Text("Past")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                Text("\(event.daysLeft)d")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(Color.countdownAccent)
            }
        }
        .padding()
        .countdownCardChrome(cornerRadius: 14, accentBottomEdge: true)
        .padding(.horizontal)
    }
}
