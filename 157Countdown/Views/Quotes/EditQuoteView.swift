//
//  EditQuoteView.swift
//  157Countdown
//

import SwiftUI

struct EditQuoteView: View {
    @ObservedObject var viewModel: CountdownViewModel
    let quote: Quote
    @Environment(\.dismiss) private var dismiss

    @State private var text: String
    @State private var author: String
    @State private var isFavorite: Bool

    init(viewModel: CountdownViewModel, quote: Quote) {
        self.viewModel = viewModel
        self.quote = quote
        _text = State(initialValue: quote.text)
        _author = State(initialValue: quote.author)
        _isFavorite = State(initialValue: quote.isFavorite)
    }

    private var trimmedText: String {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Quote", text: $text, axis: .vertical)
                        .lineLimit(3...8)
                        .foregroundStyle(.black)
                        .tint(.countdownAccent)

                    TextField("Author", text: $author)
                        .foregroundStyle(.black)
                        .tint(.countdownAccent)
                }

                Section {
                    Toggle("Favorite", isOn: $isFavorite)
                        .tint(.countdownAccent)
                }
            }
            .scrollContentBackground(.hidden)
            .countdownScreenBackground()
            .navigationTitle("Edit quote")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.countdownAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .foregroundStyle(trimmedText.isEmpty ? Color.gray : Color.countdownAccent)
                        .disabled(trimmedText.isEmpty)
                }
            }
        }
        .presentationBackground {
            CountdownDesign.screenBackground
                .ignoresSafeArea()
        }
    }

    private func save() {
        let authorTrimmed = author.trimmingCharacters(in: .whitespacesAndNewlines)
        let updated = Quote(
            id: quote.id,
            text: trimmedText,
            author: authorTrimmed.isEmpty ? "Unknown" : authorTrimmed,
            isFavorite: isFavorite
        )
        viewModel.updateQuote(updated)
        dismiss()
    }
}
