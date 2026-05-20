//
//  EditEventView.swift
//  157Countdown
//

import SwiftUI

struct EditEventView: View {
    @ObservedObject var viewModel: CountdownViewModel
    let event: Event
    @Environment(\.dismiss) private var dismiss

    @State private var titleText: String
    @State private var date: Date
    @State private var category: EventCategory
    @State private var customTagId: UUID?
    @State private var labelChoice: EventLabelChoice
    @State private var location: String
    @State private var notes: String
    @State private var reminderType: ReminderType
    @State private var customReminderDays: Int
    @State private var isFavorite: Bool

    init(viewModel: CountdownViewModel, event: Event) {
        self.viewModel = viewModel
        self.event = event
        _titleText = State(initialValue: event.title)
        _date = State(initialValue: event.date)
        _category = State(initialValue: event.category)
        _customTagId = State(initialValue: event.customTagId)
        _labelChoice = State(initialValue: EventLabelPicker.choice(from: event))
        _location = State(initialValue: event.location ?? "")
        _notes = State(initialValue: event.notes ?? "")
        _reminderType = State(initialValue: event.reminder)
        _customReminderDays = State(initialValue: event.customReminderDays ?? 1)
        _isFavorite = State(initialValue: event.isFavorite)
    }

    private var trimmedTitle: String {
        titleText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trimmedLocation: String? {
        let t = location.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? nil : t
    }

    private var trimmedNotes: String? {
        let t = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        return t.isEmpty ? nil : t
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Event title", text: $titleText)
                        .foregroundStyle(.black)
                        .tint(.countdownAccent)

                    DatePicker("Date & time", selection: $date, displayedComponents: [.date, .hourAndMinute])
                        .tint(.countdownAccent)
                }

                EventLabelPicker(viewModel: viewModel, choice: $labelChoice)
                    .onChange(of: labelChoice) { newValue in
                        EventLabelPicker.apply(choice: newValue, to: &category, customTagId: &customTagId)
                    }

                Section {
                    TextField("Place", text: $location)
                        .foregroundStyle(.black)
                        .tint(.countdownAccent)

                    TextEditor(text: $notes)
                        .frame(height: 80)
                        .foregroundStyle(.black)
                        .tint(.countdownAccent)
                } header: {
                    Text("Details").foregroundStyle(.gray)
                }

                Section {
                    Picker("Remind", selection: $reminderType) {
                        ForEach(ReminderType.allCases, id: \.self) { type in
                            Text(type.rawValue).tag(type)
                        }
                    }
                    .tint(.countdownAccent)

                    if reminderType == .custom {
                        HStack {
                            Text("Days before")
                            Spacer()
                            Stepper(value: $customReminderDays, in: 1...365) {
                                Text("\(customReminderDays)")
                            }
                            .tint(.countdownAccent)
                        }
                    }
                } header: {
                    Text("Reminder").foregroundStyle(.gray)
                }

                Section {
                    Toggle("Add to favorites", isOn: $isFavorite)
                        .tint(.countdownAccent)
                }
            }
            .foregroundStyle(.black)
            .scrollContentBackground(.hidden)
            .countdownScreenBackground()
            .navigationTitle("Edit event")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundStyle(Color.countdownAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .foregroundStyle(trimmedTitle.isEmpty ? Color.gray : Color.countdownAccent)
                    .disabled(trimmedTitle.isEmpty)
                }
            }
        }
        .presentationBackground {
            CountdownDesign.screenBackground
                .ignoresSafeArea()
        }
    }

    private func save() {
        EventLabelPicker.apply(choice: labelChoice, to: &category, customTagId: &customTagId)
        let updated = Event(
            id: event.id,
            title: trimmedTitle,
            date: date,
            category: category,
            customTagId: customTagId,
            notes: trimmedNotes,
            location: trimmedLocation,
            reminder: reminderType,
            customReminderDays: reminderType == .custom ? customReminderDays : nil,
            imageName: event.imageName,
            isFavorite: isFavorite,
            createdAt: event.createdAt
        )
        viewModel.updateEvent(updated)
        dismiss()
    }
}
