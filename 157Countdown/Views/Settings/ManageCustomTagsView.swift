//
//  ManageCustomTagsView.swift
//  157Countdown
//

import SwiftUI

struct ManageCustomTagsView: View {
    @ObservedObject var viewModel: CountdownViewModel
    @State private var showCreate = false

    var body: some View {
        List {
            Section {
                Text(AppMarketingCopy.positioningLine)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Section {
                if viewModel.customTags.isEmpty {
                    Text("No custom tags yet. Create labels for work, family, hobbies, and more.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(viewModel.customTags) { tag in
                        HStack(spacing: 12) {
                            Image(systemName: tag.icon)
                                .foregroundStyle(Color.countdownAccent)
                                .frame(width: 28)
                            Text(tag.name)
                                .foregroundStyle(.black)
                            Spacer()
                            Text("\(viewModel.events.filter { $0.customTagId == tag.id }.count)")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .onDelete(perform: deleteTags)
                }

                Button {
                    showCreate = true
                } label: {
                    Label("Add tag", systemImage: "plus.circle.fill")
                        .foregroundStyle(Color.countdownAccent)
                }
            } header: {
                Text("My tags")
                    .textCase(nil)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .navigationTitle("Custom tags")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showCreate) {
            CreateCustomTagSheet(viewModel: viewModel) { _ in }
        }
    }

    private func deleteTags(at offsets: IndexSet) {
        for index in offsets {
            viewModel.deleteCustomTag(viewModel.customTags[index])
        }
    }
}
