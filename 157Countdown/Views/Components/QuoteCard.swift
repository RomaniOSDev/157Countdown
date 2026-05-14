//
//  QuoteCard.swift
//  157Countdown
//

import SwiftUI

struct QuoteCard: View {
    let quote: Quote

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(quote.text)
                .font(.body)
                .foregroundStyle(.black)
                .italic()

            Text("— \(quote.author)")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .countdownCardChrome(cornerRadius: 14, accentBottomEdge: true)
        .padding(.horizontal)
    }
}
