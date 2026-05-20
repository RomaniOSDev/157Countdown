//
//  EventsListView.swift
//  157Countdown
//

import SwiftUI

struct EventsListView: View {
    @ObservedObject var viewModel: CountdownViewModel

    struct SelectedEvent: Hashable {
        let id: UUID
    }

    @State private var navPath = NavigationPath()
    @State private var showAddEventSheet = false
    @State private var searchText = ""

    @AppStorage("eventsListSort") private var sortRaw = EventListSort.dateAscending.rawValue
    @AppStorage("eventsListScope") private var scopeRaw = EventListScope.all.rawValue
    @AppStorage("eventsLabelFilter") private var labelFilterToken = "all"

    private var selectedSort: EventListSort {
        EventListSort(rawValue: sortRaw) ?? .dateAscending
    }

    private var selectedScope: EventListScope {
        EventListScope(rawValue: scopeRaw) ?? .all
    }

    private var labelFilter: EventListFilter {
        EventListFilter(storageToken: labelFilterToken)
    }

    private var displayedEvents: [Event] {
        viewModel.filteredEvents(
            search: searchText,
            scope: selectedScope,
            labelFilter: labelFilter,
            sort: selectedSort
        )
    }

    private var headerDateString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: Date())
    }

    var body: some View {
        NavigationStack(path: $navPath) {
            ZStack(alignment: .bottomTrailing) {
                List {
                    Section {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Events")
                                .font(.largeTitle.bold())
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [CountdownDesign.accentGlow, Color.countdownAccent],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .shadow(color: Color.countdownAccent.opacity(0.2), radius: 8, y: 3)
                            Text(headerDateString)
                                .font(.subheadline)
                                .foregroundStyle(.gray)
                            Text(AppMarketingCopy.shortTagline)
                                .font(.caption)
                                .foregroundStyle(Color.countdownAccent.opacity(0.85))
                        }
                        .listRowInsets(EdgeInsets(top: 16, leading: 20, bottom: 8, trailing: 20))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }

                    Section {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                StatCard(
                                    title: "Total events",
                                    value: "\(viewModel.events.count)",
                                    icon: "calendar",
                                    color: .countdownAccent
                                )
                                StatCard(
                                    title: "Active",
                                    value: "\(viewModel.activeEventsCount)",
                                    icon: "calendar.badge.clock",
                                    color: .countdownAccent
                                )
                                StatCard(
                                    title: "Nearest",
                                    value: viewModel.nearestEventTitle,
                                    icon: "hourglass",
                                    color: .countdownAccent
                                )
                                StatCard(
                                    title: "Today",
                                    value: "\(viewModel.todayEventsCount)",
                                    icon: "star.fill",
                                    color: .countdownAccent
                                )
                            }
                            .padding(.horizontal, 6)
                            .padding(.vertical, 4)
                        }
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }

                    Section {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Organize")
                                .font(.headline)
                                .foregroundStyle(.black)

                            Picker("Show", selection: Binding(
                                get: { EventListScope(rawValue: scopeRaw) ?? .all },
                                set: { scopeRaw = $0.rawValue }
                            )) {
                                ForEach(EventListScope.allCases) { scope in
                                    Text(scope.title).tag(scope)
                                }
                            }
                            .pickerStyle(.segmented)
                            .tint(.countdownAccent)

                            Picker("Label", selection: $labelFilterToken) {
                                Text("All labels").tag(EventListFilter.all.storageToken)
                                ForEach(EventCategory.allCases, id: \.rawValue) { cat in
                                    Text(cat.rawValue).tag(EventListFilter.preset(cat).storageToken)
                                }
                                ForEach(viewModel.customTags) { tag in
                                    Text(tag.name).tag(EventListFilter.custom(tag.id).storageToken)
                                }
                            }
                            .tint(.countdownAccent)

                            Picker("Sort by", selection: Binding(
                                get: { EventListSort(rawValue: sortRaw) ?? .dateAscending },
                                set: { sortRaw = $0.rawValue }
                            )) {
                                ForEach(EventListSort.allCases) { sort in
                                    Text(sort.title).tag(sort)
                                }
                            }
                            .tint(.countdownAccent)
                        }
                        .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                    }

                    if selectedScope != .past {
                        Section {
                            VStack(alignment: .leading, spacing: 10) {
                                Text("Closest upcoming")
                                    .font(.headline)
                                    .foregroundStyle(.black)
                                    .padding(.leading, 4)

                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 16) {
                                        ForEach(
                                            viewModel.upcomingEventsPreview(
                                                search: searchText,
                                                labelFilter: labelFilter
                                            )
                                        ) { event in
                                            EventCard(event: event, viewModel: viewModel)
                                                .onTapGesture {
                                                    navPath.append(SelectedEvent(id: event.id))
                                                }
                                        }

                                        Button {
                                            showAddEventSheet = true
                                        } label: {
                                            VStack {
                                                Image(systemName: "plus.circle.fill")
                                                    .symbolRenderingMode(.palette)
                                                    .foregroundStyle(.white, Color.countdownAccent)
                                                    .font(.largeTitle)
                                                Text("Add")
                                                    .font(.caption)
                                                    .foregroundStyle(.gray)
                                            }
                                            .frame(width: 140, height: 160)
                                            .countdownCardChrome(cornerRadius: 18)
                                        }
                                        .buttonStyle(.plain)
                                    }
                                    .padding(.horizontal, 6)
                                    .padding(.vertical, 6)
                                }
                            }
                            .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 12, trailing: 12))
                            .listRowBackground(Color.clear)
                            .listRowSeparator(.hidden)
                        }
                    }

                    Section {
                        if displayedEvents.isEmpty {
                            Text("No events match your filters.")
                                .font(.subheadline)
                                .foregroundStyle(.gray)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 24)
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                        } else {
                            ForEach(displayedEvents) { event in
                                Button {
                                    navPath.append(SelectedEvent(id: event.id))
                                } label: {
                                    EventRow(event: event, viewModel: viewModel)
                                }
                                .buttonStyle(.plain)
                                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                                .listRowSeparator(.hidden)
                                .listRowBackground(Color.clear)
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        deleteEvent(event)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }

                                    Button {
                                        toggleFavorite(event)
                                    } label: {
                                        Label("Favorite", systemImage: "star")
                                    }
                                    .tint(Color.countdownAccent)

                                    Button {
                                        duplicateEvent(event)
                                    } label: {
                                        Label("Duplicate", systemImage: "plus.square.on.square")
                                    }
                                    .tint(.blue)
                                }
                            }
                        }
                    } header: {
                        Text("All events")
                            .font(.headline)
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, -4)
                    }
                    .headerProminence(.increased)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
                .searchable(text: $searchText, prompt: "Search by title")

                floatingAddButton
                    .padding(24)
            }
            .countdownScreenBackground()
            .navigationDestination(for: SelectedEvent.self) { token in
                if let event = viewModel.events.first(where: { $0.id == token.id }) {
                    EventDetailView(viewModel: viewModel, event: event)
                } else {
                    Text("Unavailable")
                        .foregroundStyle(.gray)
                }
            }
            .sheet(isPresented: $showAddEventSheet) {
                AddEventView(viewModel: viewModel)
            }
        }
    }

    private var floatingAddButton: some View {
        Button {
            showAddEventSheet = true
        } label: {
            Image(systemName: "plus.circle.fill")
                .symbolRenderingMode(.palette)
                .foregroundStyle(.white, Color.countdownAccent)
                .font(.system(size: 56))
                .shadow(color: Color.countdownAccent.opacity(0.4), radius: 14, y: 6)
                .shadow(color: Color.black.opacity(0.12), radius: 10, y: 5)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add event")
    }

    private func deleteEvent(_ event: Event) {
        viewModel.deleteEvent(event)
    }

    private func toggleFavorite(_ event: Event) {
        viewModel.toggleFavorite(event)
    }

    private func duplicateEvent(_ event: Event) {
        viewModel.duplicateEvent(event)
    }
}
