//
//  CompletedView.swift
//  157Countdown
//

import SwiftUI

struct CompletedView: View {
    @ObservedObject var viewModel: CountdownViewModel

    var body: some View {
        NavigationStack {
            listContent
        }
        .accentColor(.countdownAccent)
        .countdownScreenBackground()
    }

    private var listContent: some View {
        List {
            ForEach(viewModel.completedEvents) { item in
                CompletedEventCard(event: item)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            viewModel.deleteCompletedEvent(item)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }

                        Button {
                            viewModel.restoreEvent(item)
                        } label: {
                            Label("Restore", systemImage: "arrow.uturn.backward")
                        }
                        .tint(Color.countdownAccent)
                    }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .navigationTitle("")
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Past events")
                    .font(.largeTitle.bold())
                    .foregroundStyle(
                        LinearGradient(
                            colors: [CountdownDesign.accentGlow, Color.countdownAccent],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(color: Color.countdownAccent.opacity(0.25), radius: 6, y: 2)
            }
        }
    }
}
