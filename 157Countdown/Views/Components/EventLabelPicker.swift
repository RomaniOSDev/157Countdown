//
//  EventLabelPicker.swift
//  157Countdown
//

import SwiftUI

/// Preset category, custom tag, or none (presets only).
enum EventLabelChoice: Hashable {
    case preset(EventCategory)
    case custom(UUID)
}

struct EventLabelPicker: View {
    @ObservedObject var viewModel: CountdownViewModel
    @Binding var choice: EventLabelChoice

    @State private var showNewTagSheet = false

    var body: some View {
        Section {
            Picker("Label", selection: $choice) {
                ForEach(EventCategory.allCases, id: \.self) { cat in
                    Label(cat.rawValue, systemImage: cat.icon)
                        .tag(EventLabelChoice.preset(cat))
                }
                ForEach(viewModel.customTags) { tag in
                    Label(tag.name, systemImage: tag.icon)
                        .tag(EventLabelChoice.custom(tag.id))
                }
            }
            .tint(.countdownAccent)

            Button {
                showNewTagSheet = true
            } label: {
                Label("Create new tag", systemImage: "plus.circle.fill")
                    .foregroundStyle(Color.countdownAccent)
            }
        } header: {
            Text("Category & tags")
                .foregroundStyle(.gray)
        } footer: {
            Text(AppMarketingCopy.customTagsFeatureBlurb)
                .font(.caption)
        }
        .sheet(isPresented: $showNewTagSheet) {
            CreateCustomTagSheet(viewModel: viewModel) { newTag in
                choice = .custom(newTag.id)
            }
        }
    }

    static func choice(from event: Event) -> EventLabelChoice {
        if let id = event.customTagId {
            return .custom(id)
        }
        return .preset(event.category)
    }

    static func apply(choice: EventLabelChoice, to category: inout EventCategory, customTagId: inout UUID?) {
        switch choice {
        case .preset(let cat):
            category = cat
            customTagId = nil
        case .custom(let id):
            customTagId = id
        }
    }
}

struct CreateCustomTagSheet: View {
    @ObservedObject var viewModel: CountdownViewModel
    var onCreated: (CustomTag) -> Void
    @Environment(\.dismiss) private var dismiss

    @State private var name = ""
    @State private var selectedIcon = "tag.fill"

    private let iconOptions = [
        "tag.fill", "briefcase.fill", "house.fill", "heart.fill", "star.fill",
        "airplane", "book.fill", "music.note", "sportscourt.fill", "leaf.fill"
    ]

    var body: some View {
        NavigationStack {
            Form {
                TextField("Tag name", text: $name)
                    .tint(.countdownAccent)

                Section("Icon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 5), spacing: 12) {
                        ForEach(iconOptions, id: \.self) { icon in
                            Button {
                                selectedIcon = icon
                            } label: {
                                Image(systemName: icon)
                                    .font(.title2)
                                    .foregroundStyle(selectedIcon == icon ? Color.countdownAccent : .gray)
                                    .frame(maxWidth: .infinity)
                                    .padding(8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(selectedIcon == icon ? Color.countdownAccent.opacity(0.12) : Color.clear)
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .scrollContentBackground(.hidden)
            .countdownScreenBackground()
            .navigationTitle("New tag")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Color.countdownAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        if let tag = viewModel.addCustomTag(name: name, icon: selectedIcon) {
                            onCreated(tag)
                            dismiss()
                        }
                    }
                    .foregroundStyle(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? .gray : Color.countdownAccent)
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
        .presentationBackground {
            CountdownDesign.screenBackground.ignoresSafeArea()
        }
    }
}
