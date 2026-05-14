//
//  AddQuoteView.swift
//  157Countdown
//

import SwiftUI

struct AddQuoteView: View {
    @ObservedObject var viewModel: CountdownViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var text = ""
    @State private var author = ""
    @State private var isFavorite = false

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
                    Toggle("Add to favorites", isOn: $isFavorite)
                        .tint(.countdownAccent)
                }
            }
            .scrollContentBackground(.hidden)
            .countdownScreenBackground()
            .navigationTitle("New quote")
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
        let quote = Quote(
            id: UUID(),
            text: trimmedText,
            author: authorTrimmed.isEmpty ? "Unknown" : authorTrimmed,
            isFavorite: isFavorite
        )
        viewModel.addQuote(quote)
        dismiss()
    }
}
