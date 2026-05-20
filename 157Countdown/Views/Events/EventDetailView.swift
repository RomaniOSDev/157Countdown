//
//  EventDetailView.swift
//  157Countdown
//

import SwiftUI

struct EventDetailView: View {
    @ObservedObject var viewModel: CountdownViewModel
    let eventId: UUID
    @Environment(\.dismiss) private var dismiss

    @State private var showEditSheet = false
    @State private var showDeleteConfirmation = false

    init(viewModel: CountdownViewModel, event: Event) {
        self.viewModel = viewModel
        eventId = event.id
    }

    var body: some View {
        Group {
            if let event = viewModel.events.first(where: { $0.id == eventId }) {
                ScrollView {
                    VStack(spacing: 24) {
                        hero(event)

                        detailBlock(event)

                        actionButtons(event)
                    }
                    .padding(.vertical)
                }
                .countdownScreenBackground()
                .navigationBarTitleDisplayMode(.inline)
                .sheet(isPresented: $showEditSheet) {
                    EditEventView(viewModel: viewModel, event: event)
                }
                .confirmationDialog(
                    "Delete this event?",
                    isPresented: $showDeleteConfirmation,
                    titleVisibility: .visible
                ) {
                    Button("Delete", role: .destructive) {
                        viewModel.deleteEvent(event)
                        dismiss()
                    }
                    Button("Cancel", role: .cancel) {}
                }
            } else {
                VStack(spacing: 12) {
                    Image(systemName: "calendar.badge.exclamationmark")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("Event not found")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .countdownScreenBackground()
            }
        }
    }

    @ViewBuilder
    private func hero(_ event: Event) -> some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                CountdownDesign.accentGlow.opacity(0.45),
                                Color.countdownAccent.opacity(0.15),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 20,
                            endRadius: 95
                        )
                    )
                    .frame(width: 190, height: 190)
                    .shadow(color: Color.countdownAccent.opacity(0.35), radius: 24, y: 12)

                Circle()
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.95),
                                Color.countdownAccent.opacity(0.35)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
                    .frame(width: 132, height: 132)
                    .shadow(color: Color.black.opacity(0.06), radius: 8, y: 4)

            Image(systemName: event.displayIcon(customTags: viewModel.customTags))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.white, CountdownDesign.accentGlow],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .font(.system(size: 56))
                .shadow(color: Color.black.opacity(0.2), radius: 6, y: 3)
            }

            Text(event.title)
                .font(.largeTitle.bold())
                .foregroundStyle(.black)
                .multilineTextAlignment(.center)
                .shadow(color: Color.black.opacity(0.04), radius: 2, y: 1)

            Text(event.formattedDateTime)
                .font(.headline)
                .foregroundStyle(.secondary)

            Text(event.displayLabel(customTags: viewModel.customTags))
                .font(.subheadline.weight(.medium))
                .foregroundStyle(Color.countdownAccent)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.countdownAccent.opacity(0.1))
                .clipShape(Capsule())

            if event.isPast {
                Text(event.statusText)
                    .font(.title3)
                    .foregroundStyle(.secondary)
            } else if event.isToday {
                Text("TODAY!")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [CountdownDesign.accentGlow, Color.countdownAccent],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(color: Color.countdownAccent.opacity(0.45), radius: 12, y: 4)
            } else {
                Text("\(event.daysLeft)")
                    .font(.system(size: 72, weight: .bold))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [CountdownDesign.accentGlow, Color.countdownAccent, CountdownDesign.accentDeep],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.countdownAccent.opacity(0.35), radius: 16, y: 8)

                Text(event.daysLeft == 1 ? "day" : "days")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 12)
        .countdownCardChrome(cornerRadius: 28, accentBottomEdge: true)
        .padding(.horizontal)
    }

    @ViewBuilder
    private func detailBlock(_ event: Event) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if let location = event.location, !location.isEmpty {
                HStack {
                    Image(systemName: "location.fill")
                        .foregroundStyle(Color.countdownAccent)
                        .frame(width: 24)
                    Text(location).foregroundStyle(.black)
                }
            }

            if let notes = event.notes, !notes.isEmpty {
                HStack(alignment: .top) {
                    Image(systemName: "note.text")
                        .foregroundStyle(Color.countdownAccent)
                        .frame(width: 24)
                    Text(notes).foregroundStyle(.black)
                }
            }

            HStack {
                Image(systemName: "bell.fill")
                    .foregroundStyle(Color.countdownAccent)
                    .frame(width: 24)
                Text(event.reminder.rawValue).foregroundStyle(.black)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .countdownCardChrome(cornerRadius: 18)
        .padding(.horizontal)
    }

    private func actionButtons(_ event: Event) -> some View {
        HStack(spacing: 12) {
            Button {
                showEditSheet = true
            } label: {
                Text("Edit")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(CountdownDesign.primaryButtonGradient)
                    .foregroundStyle(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .shadow(color: Color.countdownAccent.opacity(0.45), radius: 12, y: 6)
                    .shadow(color: Color.black.opacity(0.08), radius: 8, y: 4)
            }

            Button {
                showDeleteConfirmation = true
            } label: {
                Text("Delete")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.06), radius: 8, y: 4)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(CountdownDesign.subtleStrokeGradient, lineWidth: 2)
                    )
                    .foregroundStyle(Color.countdownAccent)
            }
        }
        .padding(.horizontal)
    }
}
