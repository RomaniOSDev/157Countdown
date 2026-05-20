//
//  EventRow.swift
//  157Countdown
//

import SwiftUI

struct EventRow: View {
    let event: Event
    @ObservedObject var viewModel: CountdownViewModel

    var body: some View {
        HStack {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color.countdownAccent.opacity(0.2),
                                Color.countdownAccent.opacity(0.06)
                            ],
                            center: .center,
                            startRadius: 4,
                            endRadius: 22
                        )
                    )
                    .frame(width: 44, height: 44)

                Image(systemName: event.displayIcon(customTags: viewModel.customTags))
                    .foregroundStyle(Color.countdownAccent)
                    .font(.body)
            }

            VStack(alignment: .leading) {
                Text(event.title)
                    .foregroundStyle(.black)
                    .font(.headline)

                Text(event.displayLabel(customTags: viewModel.customTags))
                    .font(.caption2)
                    .foregroundStyle(Color.countdownAccent.opacity(0.9))

                Text(event.formattedDate)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            VStack(alignment: .trailing) {
                if event.isPast {
                    Text("Past")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(abs(event.daysLeft))")
                        .font(.headline)
                        .foregroundStyle(.secondary)
                } else if event.isToday {
                    Text("Today!")
                        .font(.headline)
                        .foregroundStyle(
                            LinearGradient(
                                colors: [CountdownDesign.accentGlow, Color.countdownAccent],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                } else {
                    Text("\(event.daysLeft)")
                        .font(.title3)
                        .bold()
                        .foregroundStyle(event.daysLeft <= 7 ? Color.countdownAccent : Color.black)
                    Text(event.daysLeft == 1 ? "day" : "days")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 70, alignment: .trailing)
        }
        .padding()
        .countdownCardChrome(cornerRadius: 14)
    }
}
