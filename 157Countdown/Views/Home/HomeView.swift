//
//  HomeView.swift
//  157Countdown
//

import SwiftUI

/// Root dashboard: widget-style sections, rich SF Symbol visuals, shortcuts to other tabs.
struct HomeView: View {
    @ObservedObject var viewModel: CountdownViewModel
    @Binding var selectedTab: Int

    @State private var navPath = NavigationPath()
    @State private var showAddEvent = false

    private let heroBackdropSymbols: [(String, CGFloat, CGFloat, CGFloat)] = [
        ("calendar", 140, -120, 12),
        ("gift.fill", 110, 100, -8),
        ("airplane", 95, -90, 160),
        ("sparkles", 80, 130, -20),
        ("clock.fill", 70, 40, 150),
        ("heart.fill", 88, -40, -140),
        ("music.note", 76, 150, 90)
    ]

    private var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        switch h {
        case 5 ..< 12: return "Good morning"
        case 12 ..< 17: return "Good afternoon"
        case 17 ..< 22: return "Good evening"
        default: return "Good night"
        }
    }

    private var headerDateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMMM d"
        formatter.locale = Locale(identifier: "en_US")
        return formatter.string(from: Date())
    }

    var body: some View {
        NavigationStack(path: $navPath) {
            ScrollView {
                VStack(spacing: 22) {
                    heroSection

                    if let highlight = viewModel.nextHighlightEvent {
                        featuredEventSection(highlight)
                    } else {
                        emptyHeroCallout
                    }

                    statsWidgetsGrid

                    if !viewModel.todaysEventsList.isEmpty {
                        todayStripSection
                    }

                    if !viewModel.eventsThisWeek.isEmpty {
                        weekStripSection
                    }

                    quoteWidget

                    shortcutsSection
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 28)
            }
            .countdownScreenBackground()
            .navigationTitle("")
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Overview")
                        .font(.title2.bold())
                        .foregroundStyle(
                            LinearGradient(
                                colors: [CountdownDesign.accentGlow, Color.countdownAccent],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .shadow(color: Color.countdownAccent.opacity(0.22), radius: 6, y: 2)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddEvent = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .symbolRenderingMode(.palette)
                            .foregroundStyle(.white, Color.countdownAccent)
                            .font(.title2)
                    }
                    .accessibilityLabel("Add event")
                }
            }
            .navigationDestination(for: UUID.self) { id in
                if let event = viewModel.events.first(where: { $0.id == id }) {
                    EventDetailView(viewModel: viewModel, event: event)
                } else {
                    Text("Unavailable").foregroundStyle(.gray)
                }
            }
            .sheet(isPresented: $showAddEvent) {
                AddEventView(viewModel: viewModel)
            }
        }
    }

    // MARK: - Hero

    private var heroSection: some View {
        ZStack(alignment: .topLeading) {
            HomeSymbolBackdrop(symbols: heroBackdropSymbols)

            VStack(alignment: .leading, spacing: 10) {
                Text(greeting)
                    .font(.title.bold())
                    .foregroundStyle(.black)

                Text(headerDateString)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                HStack(spacing: 14) {
                    Image(systemName: "sun.max.fill")
                        .font(.title)
                        .foregroundStyle(Color.orange.opacity(0.85))
                    Image(systemName: "cloud.sun.fill")
                        .font(.title2)
                        .foregroundStyle(.cyan.opacity(0.7))
                    Image(systemName: "moon.stars.fill")
                        .font(.title3)
                        .foregroundStyle(.indigo.opacity(0.55))
                }
                .padding(.top, 4)
            }
            .padding(22)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white,
                            Color.countdownAccent.opacity(0.06)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [Color.white.opacity(0.95), Color.countdownAccent.opacity(0.18)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1.5
                )
        )
        .countdownInnerHighlight(cornerRadius: 28)
        .countdownShadowLift(radius: 18, y: 10)
        .padding(.top, 8)
    }

    private var emptyHeroCallout: some View {
        HomeWidgetShell(
            title: "Your timeline starts here",
            subtitle: "Add an event to see countdowns and reminders.",
            systemImage: "calendar.badge.plus",
            accentInside: true
        ) {
            Button {
                showAddEvent = true
            } label: {
                Label("Create event", systemImage: "plus.circle.fill")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        LinearGradient(
                            colors: [Color.white.opacity(0.32), Color.white.opacity(0.12)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .shadow(color: Color.black.opacity(0.12), radius: 8, y: 4)
                    .foregroundStyle(Color.white)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Featured event

    private func featuredEventSection(_ event: Event) -> some View {
        NavigationLink(value: event.id) {
            HomeWidgetShell(
                title: "Next on your calendar",
                subtitle: event.formattedDateTime,
                systemImage: event.displayIcon(customTags: viewModel.customTags),
                accentInside: true
            ) {
                HStack(alignment: .center, spacing: 16) {
                    HomeAccentOrb(systemImage: event.displayIcon(customTags: viewModel.customTags))

                    VStack(alignment: .leading, spacing: 8) {
                        Text(event.title)
                            .font(.title3.bold())
                            .foregroundStyle(Color.white)
                            .multilineTextAlignment(.leading)

                        if event.isToday {
                            Text("Today")
                                .font(.caption.weight(.bold))
                                .padding(.horizontal, 10)
                                .padding(.vertical, 4)
                                .background(Color.white.opacity(0.22))
                                .clipShape(Capsule())
                                .foregroundStyle(Color.white)
                        } else if event.isPast {
                            Text(event.statusText)
                                .font(.caption)
                                .foregroundStyle(Color.white.opacity(0.9))
                        } else {
                            HStack(alignment: .firstTextBaseline, spacing: 4) {
                                Text("\(event.daysLeft)")
                                    .font(.system(size: 36, weight: .heavy, design: .rounded))
                                    .foregroundStyle(Color.white)
                                Text(event.daysLeft == 1 ? "day left" : "days left")
                                    .font(.subheadline.weight(.medium))
                                    .foregroundStyle(Color.white.opacity(0.9))
                            }
                        }

                        if let place = event.location, !place.isEmpty {
                            Label(place, systemImage: "mappin.and.ellipse")
                                .font(.caption)
                                .foregroundStyle(Color.white.opacity(0.85))
                                .lineLimit(1)
                        }
                    }
                    Spacer(minLength: 0)

                    Image(systemName: "chevron.right")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color.white.opacity(0.9))
                }
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Stats grid

    private var statsWidgetsGrid: some View {
        let columns = [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)]

        return LazyVGrid(columns: columns, spacing: 12) {
            HomeWidgetShell(
                title: "Active",
                subtitle: "\(viewModel.activeEventsCount) upcoming",
                systemImage: "calendar.badge.clock"
            ) {
                Text("\(viewModel.activeEventsCount)")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.black)
            }

            HomeWidgetShell(
                title: "Today",
                subtitle: viewModel.todayEventsCount == 0 ? "Nothing scheduled" : "\(viewModel.todayEventsCount) event(s)",
                systemImage: "star.fill"
            ) {
                if viewModel.todayEventsCount == 0 {
                    Image(systemName: "cup.and.saucer.fill")
                        .font(.title)
                        .foregroundStyle(Color.countdownAccent.opacity(0.45))
                } else {
                    HStack(spacing: 8) {
                        ForEach(0 ..< min(3, viewModel.todayEventsCount), id: \.self) { i in
                            Image(systemName: "sparkles")
                                .font(.title2)
                                .foregroundStyle(Color.countdownAccent.opacity(1.0 - Double(i) * 0.2))
                        }
                    }
                }
            }

            HomeWidgetShell(
                title: "Favorites",
                subtitle: "Starred events",
                systemImage: "heart.fill"
            ) {
                Text("\(viewModel.favoriteEventsCount)")
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.black)
            }

            HomeWidgetShell(
                title: "Archive",
                subtitle: "\(viewModel.completedEvents.count) completed",
                systemImage: "archivebox.fill"
            ) {
                Button {
                    selectedTab = MainTab.archive.rawValue
                } label: {
                    Label("Open", systemImage: "arrow.right.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.countdownAccent)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Today

    private var todayStripSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Today", systemImage: "sun.max.fill")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.todaysEventsList) { event in
                        NavigationLink(value: event.id) {
                            todayCard(event)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func todayCard(_ event: Event) -> some View {
        HStack(spacing: 12) {
            Image(systemName: event.displayIcon(customTags: viewModel.customTags))
                .font(.title2)
                .foregroundStyle(Color.countdownAccent)
                .frame(width: 44, height: 44)
                .background(Color.countdownAccent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.headline)
                    .foregroundStyle(.black)
                    .lineLimit(1)
                Text(event.formattedDateTime)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
        }
        .padding(14)
        .frame(width: 280, alignment: .leading)
        .countdownCardChrome(cornerRadius: 18)
    }

    // MARK: - This week

    private var weekStripSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Next 7 days", systemImage: "calendar")

            VStack(spacing: 10) {
                ForEach(viewModel.eventsThisWeek.prefix(4)) { event in
                    NavigationLink(value: event.id) {
                        HStack(spacing: 12) {
                            Image(systemName: event.displayIcon(customTags: viewModel.customTags))
                                .foregroundStyle(Color.countdownAccent)
                                .frame(width: 36, height: 36)
                                .background(Color.countdownAccent.opacity(0.12))
                                .clipShape(Circle())

                            VStack(alignment: .leading, spacing: 2) {
                                Text(event.title)
                                    .font(.subheadline.weight(.semibold))
                                    .foregroundStyle(.black)
                                Text(shortWeekdayDate(event.date))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            if !event.isToday {
                                Text("\(event.daysLeft)d")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(Color.countdownAccent)
                            } else {
                                Text("Today")
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(Color.countdownAccent)
                            }
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.tertiary)
                        }
                        .padding(12)
                        .countdownCardChrome(cornerRadius: 14)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func shortWeekdayDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "EEE · MMM d · HH:mm"
        f.locale = Locale(identifier: "en_US")
        return f.string(from: date)
    }

    // MARK: - Quote

    private var quoteWidget: some View {
        let q = viewModel.quoteOfTheDay
        return HomeWidgetShell(
            title: "Daily spark",
            subtitle: "From your quote library",
            systemImage: "quote.opening"
        ) {
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "text.quote")
                        .font(.largeTitle)
                        .foregroundStyle(Color.countdownAccent.opacity(0.35))

                    Text(q.text)
                        .font(.body.italic())
                        .foregroundStyle(.black)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Text("— \(q.author)")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Button {
                    selectedTab = MainTab.quotes.rawValue
                } label: {
                    Label("Open inspiration", systemImage: "arrow.right.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.countdownAccent)
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Shortcuts

    private var shortcutsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Jump to", systemImage: "square.grid.2x2.fill")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 14) {
                HomeTabShortcut(title: "Events", systemImage: "calendar") {
                    selectedTab = MainTab.events.rawValue
                }
                HomeTabShortcut(title: "Calendar", systemImage: "calendar.day.timeline.left") {
                    selectedTab = MainTab.calendar.rawValue
                }
                HomeTabShortcut(title: "Inspire", systemImage: "quote.opening") {
                    selectedTab = MainTab.quotes.rawValue
                }
                HomeTabShortcut(title: "Archive", systemImage: "archivebox.fill") {
                    selectedTab = MainTab.archive.rawValue
                }
                HomeTabShortcut(title: "Add event", systemImage: "plus.circle.fill") {
                    showAddEvent = true
                }
                HomeTabShortcut(title: "Overview", systemImage: "house.fill") {
                    selectedTab = MainTab.home.rawValue
                }
            }
        }
    }

    private func sectionHeader(_ title: String, systemImage: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: systemImage)
                .foregroundStyle(Color.countdownAccent)
            Text(title)
                .font(.headline)
                .foregroundStyle(.black)
        }
    }
}

// MARK: - Tab indices (keep in sync with ContentView)

private enum MainTab: Int {
    case home = 0
    case events = 1
    case calendar = 2
    case quotes = 3
    case archive = 4
}

#if DEBUG
#Preview {
    HomeView(viewModel: CountdownViewModel(), selectedTab: .constant(0))
}
#endif
