//
//  StatCard.swift
//  157Countdown
//

import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [color, color.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                Text(title)
                    .foregroundStyle(.secondary)
                    .font(.caption)
            }

            Text(value)
                .foregroundStyle(.black)
                .font(.title2)
                .bold()
                .lineLimit(2)
                .minimumScaleFactor(0.75)
        }
        .padding()
        .frame(width: 168, alignment: .leading)
        .countdownCardChrome(cornerRadius: 14, accentBottomEdge: true)
    }
}
