//
//  QuotesView.swift
//  157Countdown
//

import SwiftUI

struct QuotesView: View {
    @ObservedObject var viewModel: CountdownViewModel

    /// When set, spotlight shows this quote from `viewModel.quotes` (stays in sync after edits).
    @State private var spotlightOverrideId: UUID?
    @State private var showAddQuote = false
    @State private var quoteToEdit: Quote?

    private var spotlightQuote: Quote {
        if let id = spotlightOverrideId,
           let quote = viewModel.quotes.first(where: { $0.id == id }) {
            return quote
        }
        return viewModel.quoteOfTheDay
    }

    var body: some View {
        NavigationStack {
            listContent
        }
        .accentColor(.countdownAccent)
        .countdownScreenBackground()
    }

    private var listContent: some View {
        List {
            Section {
                VStack(spacing: 16) {
                    Image(systemName: "quote.opening")
                        .font(.largeTitle)
                        .foregroundStyle(Color.countdownAccent)

                    Text(spotlightQuote.text)
                        .font(.title3)
                        .italic()
                        .foregroundStyle(.black)
                        .multilineTextAlignment(.center)

                    Text("— \(spotlightQuote.author)")
                        .font(.caption)
                        .foregroundStyle(.gray)

                    VStack(spacing: 12) {
                        HStack(spacing: 16) {
                            Button {
                                viewModel.toggleQuoteFavorite(spotlightQuote)
                            } label: {
                                Label(
                                    isSpotlightFavorite ? "Remove from favorites" : "Save to favorites",
                                    systemImage: isSpotlightFavorite ? "star.fill" : "star"
                                )
                                .foregroundStyle(Color.countdownAccent)
                            }
                            .buttonStyle(.plain)

                            Button {
                                pickRandomQuote()
                            } label: {
                                Label("Another quote", systemImage: "shuffle")
                                    .foregroundStyle(Color.countdownAccent)
                            }
                            .buttonStyle(.plain)
                            .disabled(viewModel.quotes.isEmpty)
                        }

                        if spotlightOverrideId != nil {
                            Button {
                                spotlightOverrideId = nil
                            } label: {
                                Label("Quote of the day", systemImage: "sun.max")
                                    .foregroundStyle(.gray)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .font(.subheadline)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
            }

            Section {
                ForEach(viewModel.favoriteQuotes) { quote in
                    QuoteCard(quote: quote)
                        .contentShape(Rectangle())
                        .onTapGesture { quoteToEdit = quote }
                        .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                            Button(role: .destructive) {
                                removeQuote(quote)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            } header: {
                Text("Favorite quotes")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .textCase(nil)
                    .padding(.bottom, 4)
            }

            Section {
                if viewModel.quotesSortedForList.isEmpty {
                    Text("No quotes yet. Tap + to add one.")
                        .font(.subheadline)
                        .foregroundStyle(.gray)
                        .listRowBackground(Color.clear)
                } else {
                    ForEach(viewModel.quotesSortedForList) { quote in
                        QuoteCard(quote: quote)
                            .contentShape(Rectangle())
                            .onTapGesture { quoteToEdit = quote }
                            .listRowInsets(EdgeInsets(top: 6, leading: 0, bottom: 6, trailing: 0))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    removeQuote(quote)
                                } label: {
                                    Label("Delete", systemImage: "trash")
                                }
                            }
                    }
                }
            } header: {
                Text("All quotes")
                    .font(.headline)
                    .foregroundStyle(.black)
                    .textCase(nil)
                    .padding(.bottom, 4)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .navigationTitle("")
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Inspiration")
                    .font(.largeTitle.bold())
                    .foregroundStyle(
                        LinearGradient(
                            colors: [CountdownDesign.accentGlow, Color.countdownAccent],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(color: Color.countdownAccent.opacity(0.22), radius: 8, y: 3)
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddQuote = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(.white, Color.countdownAccent)
                }
                .accessibilityLabel("Add quote")
            }
        }
        .sheet(isPresented: $showAddQuote) {
            AddQuoteView(viewModel: viewModel)
        }
        .sheet(item: $quoteToEdit) { quote in
            EditQuoteView(viewModel: viewModel, quote: quote)
        }
    }

    private var isSpotlightFavorite: Bool {
        viewModel.quotes.first(where: { $0.id == spotlightQuote.id })?.isFavorite ?? false
    }

    private func pickRandomQuote() {
        guard !viewModel.quotes.isEmpty else { return }
        let pool = viewModel.quotes.filter { $0.id != spotlightQuote.id }
        if let next = pool.randomElement() {
            spotlightOverrideId = next.id
        } else if let only = viewModel.quotes.first {
            spotlightOverrideId = only.id
        }
    }

    private func removeQuote(_ quote: Quote) {
        if spotlightOverrideId == quote.id {
            spotlightOverrideId = nil
        }
        viewModel.deleteQuote(quote)
    }
}
