//
//  CountdownViewModel.swift
//  157Countdown
//

import Combine
import Foundation
import UserNotifications

@MainActor
final class CountdownViewModel: ObservableObject {
    @Published private(set) var events: [Event] = []
    @Published private(set) var quotes: [Quote] = []
    @Published private(set) var completedEvents: [CompletedEvent] = []
    @Published private(set) var customTags: [CustomTag] = []

    init() {
        loadFromUserDefaults()
    }

    var activeEventsCount: Int {
        events.filter { !$0.isPast }.count
    }

    var todayEventsCount: Int {
        events.filter(\.isToday).count
    }

    /// Next non-past event (includes today), earliest first — for Home hero.
    var nextHighlightEvent: Event? {
        events.filter { !$0.isPast }.sorted { $0.date < $1.date }.first
    }

    var todaysEventsList: [Event] {
        events.filter(\.isToday).sorted { $0.date < $1.date }
    }

    var favoriteEventsCount: Int {
        events.filter(\.isFavorite).count
    }

    /// Upcoming events within the next 7 days (from now), excluding past.
    var eventsThisWeek: [Event] {
        let cal = Calendar.current
        let now = Date()
        guard let end = cal.date(byAdding: .day, value: 7, to: now) else { return [] }
        return events
            .filter { !$0.isPast && $0.date <= end }
            .sorted { $0.date < $1.date }
    }

    var nearestEventTitle: String {
        upcomingEvents.first?.title ?? "—"
    }

    var upcomingEvents: [Event] {
        events.filter { !$0.isPast && !$0.isToday }
            .sorted { $0.date < $1.date }
            .prefix(5)
            .map { $0 }
    }

    var sortedEvents: [Event] {
        events.sorted { $0.date < $1.date }
    }

    /// Events after scope, optional category, search, and sort (for the main list).
    func filteredEvents(
        search: String,
        scope: EventListScope,
        labelFilter: EventListFilter,
        sort: EventListSort
    ) -> [Event] {
        var result: [Event] = events
        switch scope {
        case .all:
            break
        case .upcoming:
            result = result.filter { !$0.isPast }
        case .past:
            result = result.filter(\.isPast)
        case .favorites:
            result = result.filter(\.isFavorite)
        }
        if labelFilter != .all {
            result = result.filter { $0.matches(filter: labelFilter, customTags: customTags) }
        }
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            result = result.filter { $0.title.localizedCaseInsensitiveContains(query) }
        }
        switch sort {
        case .dateAscending:
            result.sort { $0.date < $1.date }
        case .dateDescending:
            result.sort { $0.date > $1.date }
        case .titleAZ:
            result.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        case .daysLeftAscending:
            result.sort { $0.daysLeft < $1.daysLeft }
        }
        return result
    }

    /// Next upcoming events for the horizontal strip (not past, not today), with optional category + search.
    func upcomingEventsPreview(search: String, labelFilter: EventListFilter) -> [Event] {
        var result = events.filter { !$0.isPast && !$0.isToday }
        if labelFilter != .all {
            result = result.filter { $0.matches(filter: labelFilter, customTags: customTags) }
        }
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            result = result.filter { $0.title.localizedCaseInsensitiveContains(query) }
        }
        return result.sorted { $0.date < $1.date }.prefix(5).map { $0 }
    }

    var favoriteQuotes: [Quote] {
        quotes.filter(\.isFavorite)
    }

    var quoteOfTheDay: Quote {
        let calendar = Calendar.current
        let dayOfYear = calendar.ordinality(of: .day, in: .year, for: Date()) ?? 1
        guard !quotes.isEmpty else {
            return Quote(
                id: UUID(),
                text: "Live each day as if it were worth celebrating.",
                author: "Unknown",
                isFavorite: false
            )
        }
        return quotes[dayOfYear % quotes.count]
    }

    func hasEvent(on date: Date) -> Bool {
        let calendar = Calendar.current
        return events.contains { calendar.isDate($0.date, inSameDayAs: date) }
    }

    func eventCount(on date: Date) -> Int {
        let calendar = Calendar.current
        return events.filter { calendar.isDate($0.date, inSameDayAs: date) }.count
    }

    func eventsOnDate(_ date: Date) -> [Event] {
        let calendar = Calendar.current
        return events.filter { calendar.isDate($0.date, inSameDayAs: date) }
            .sorted { $0.date < $1.date }
    }

    func addEvent(_ event: Event) {
        events.append(event)
        scheduleNotification(for: event)
        saveToUserDefaults()
    }

    func updateEvent(_ event: Event) {
        guard let index = events.firstIndex(where: { $0.id == event.id }) else { return }
        cancelNotification(for: events[index])
        events[index] = event
        scheduleNotification(for: event)
        saveToUserDefaults()
    }

    func deleteEvent(_ event: Event) {
        events.removeAll { $0.id == event.id }
        cancelNotification(for: event)

        let completed = CompletedEvent(
            id: UUID(),
            eventId: event.id,
            title: event.title,
            date: event.date,
            completedDate: Date(),
            notes: event.notes
        )
        completedEvents.append(completed)

        saveToUserDefaults()
    }

    func restoreEvent(_ completed: CompletedEvent) {
        let restoredEvent = Event(
            id: completed.eventId,
            title: completed.title,
            date: completed.date,
            category: .other,
            customTagId: nil,
            notes: completed.notes,
            location: nil,
            reminder: .none,
            customReminderDays: nil,
            imageName: nil,
            isFavorite: false,
            createdAt: Date()
        )
        events.append(restoredEvent)
        completedEvents.removeAll { $0.id == completed.id }
        saveToUserDefaults()
    }

    func deleteCompletedEvent(_ completed: CompletedEvent) {
        completedEvents.removeAll { $0.id == completed.id }
        saveToUserDefaults()
    }

    func toggleFavorite(_ event: Event) {
        guard let index = events.firstIndex(where: { $0.id == event.id }) else { return }
        var updated = events[index]
        updated.isFavorite.toggle()
        events[index] = updated
        saveToUserDefaults()
    }

    func toggleQuoteFavorite(_ quote: Quote) {
        guard let index = quotes.firstIndex(where: { $0.id == quote.id }) else { return }
        var updated = quotes[index]
        updated.isFavorite.toggle()
        quotes[index] = updated
        saveToUserDefaults()
    }

    func addCustomTag(name: String, icon: String = "tag.fill") -> CustomTag? {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        let tag = CustomTag(name: trimmed, icon: icon)
        customTags.append(tag)
        saveToUserDefaults()
        return tag
    }

    func updateCustomTag(_ tag: CustomTag) {
        guard let index = customTags.firstIndex(where: { $0.id == tag.id }) else { return }
        customTags[index] = tag
        saveToUserDefaults()
    }

    func deleteCustomTag(_ tag: CustomTag) {
        customTags.removeAll { $0.id == tag.id }
        for index in events.indices where events[index].customTagId == tag.id {
            events[index].customTagId = nil
        }
        saveToUserDefaults()
    }

    func tag(by id: UUID) -> CustomTag? {
        customTags.first { $0.id == id }
    }

    func duplicateEvent(_ event: Event) {
        let newEvent = Event(
            id: UUID(),
            title: "\(event.title) (copy)",
            date: event.date,
            category: event.category,
            customTagId: event.customTagId,
            notes: event.notes,
            location: event.location,
            reminder: event.reminder,
            customReminderDays: event.customReminderDays,
            imageName: nil,
            isFavorite: false,
            createdAt: Date()
        )
        events.append(newEvent)
        scheduleNotification(for: newEvent)
        saveToUserDefaults()
    }

    func deleteQuote(_ quote: Quote) {
        quotes.removeAll { $0.id == quote.id }
        saveToUserDefaults()
    }

    func addQuote(_ quote: Quote) {
        quotes.append(quote)
        saveToUserDefaults()
    }

    func updateQuote(_ quote: Quote) {
        guard let index = quotes.firstIndex(where: { $0.id == quote.id }) else { return }
        quotes[index] = quote
        saveToUserDefaults()
    }

    var quotesSortedForList: [Quote] {
        quotes.sorted {
            let a = $0.author.localizedCaseInsensitiveCompare($1.author)
            if a != .orderedSame { return a == .orderedAscending }
            return $0.text.localizedCaseInsensitiveCompare($1.text) == .orderedAscending
        }
    }

    private func scheduleNotification(for event: Event) {
        guard event.date > Date() else { return }

        let reminderDays: Int
        switch event.reminder {
        case .onDay:
            reminderDays = 0
        case .dayBefore:
            reminderDays = 1
        case .weekBefore:
            reminderDays = 7
        case .monthBefore:
            reminderDays = 30
        case .custom:
            reminderDays = event.customReminderDays ?? 0
        case .none:
            return
        }

        guard let notificationDate = Calendar.current.date(byAdding: .day, value: -reminderDays, to: event.date),
              notificationDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "Event reminder"
        if reminderDays == 0 {
            content.body = "“\(event.title)” is today."
        } else if reminderDays == 1 {
            content.body = "“\(event.title)” is tomorrow."
        } else {
            content.body = "“\(event.title)” is in \(reminderDays) days."
        }
        content.sound = .default

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: notificationDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)

        let request = UNNotificationRequest(identifier: event.id.uuidString, content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    private func cancelNotification(for event: Event) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [event.id.uuidString])
    }

    private let eventsKey = "countdown_events"
    private let quotesKey = "countdown_quotes"
    private let completedKey = "countdown_completed"
    private let customTagsKey = "countdown_custom_tags"

    func saveToUserDefaults() {
        if let encoded = try? JSONEncoder().encode(events) {
            UserDefaults.standard.set(encoded, forKey: eventsKey)
        }
        if let encoded = try? JSONEncoder().encode(quotes) {
            UserDefaults.standard.set(encoded, forKey: quotesKey)
        }
        if let encoded = try? JSONEncoder().encode(completedEvents) {
            UserDefaults.standard.set(encoded, forKey: completedKey)
        }
        if let encoded = try? JSONEncoder().encode(customTags) {
            UserDefaults.standard.set(encoded, forKey: customTagsKey)
        }
    }

    func loadFromUserDefaults() {
        if let data = UserDefaults.standard.data(forKey: eventsKey),
           let decoded = try? JSONDecoder().decode([Event].self, from: data) {
            events = decoded
        }

        if let data = UserDefaults.standard.data(forKey: customTagsKey),
           let decoded = try? JSONDecoder().decode([CustomTag].self, from: data) {
            customTags = decoded
        }

        if let data = UserDefaults.standard.data(forKey: quotesKey),
           let decoded = try? JSONDecoder().decode([Quote].self, from: data) {
            quotes = decoded
        }

        if let data = UserDefaults.standard.data(forKey: completedKey),
           let decoded = try? JSONDecoder().decode([CompletedEvent].self, from: data) {
            completedEvents = decoded
        }

        if events.isEmpty {
            loadDemoData()
        }
    }

    private func loadDemoData() {
        let nextYear = Calendar.current.component(.year, from: Date()) + 1
        let event1 = Event(
            id: UUID(),
            title: "New Year's Day",
            date: Calendar.current.date(from: DateComponents(year: nextYear, month: 1, day: 1)) ?? Date(),
            category: .holiday,
            customTagId: nil,
            notes: "Family gathering",
            location: "Home",
            reminder: .weekBefore,
            customReminderDays: nil,
            imageName: nil,
            isFavorite: true,
            createdAt: Date()
        )

        let event2 = Event(
            id: UUID(),
            title: "Birthday",
            date: Calendar.current.date(byAdding: .day, value: 25, to: Date()) ?? Date(),
            category: .birthday,
            customTagId: nil,
            notes: "Gift is ready",
            location: "Restaurant",
            reminder: .dayBefore,
            customReminderDays: nil,
            imageName: nil,
            isFavorite: false,
            createdAt: Date()
        )

        let workTag = CustomTag(name: "Side project", icon: "briefcase.fill")
        let familyTag = CustomTag(name: "Family", icon: "figure.2.and.child.holdinghands")
        customTags = [workTag, familyTag]

        let event3 = Event(
            id: UUID(),
            title: "Vacation",
            date: Calendar.current.date(byAdding: .day, value: 45, to: Date()) ?? Date(),
            category: .vacation,
            customTagId: familyTag.id,
            notes: "Tickets booked",
            location: "Beach",
            reminder: .monthBefore,
            customReminderDays: nil,
            imageName: nil,
            isFavorite: true,
            createdAt: Date()
        )

        let event4 = Event(
            id: UUID(),
            title: "Product launch",
            date: Calendar.current.date(byAdding: .day, value: 12, to: Date()) ?? Date(),
            category: .deadline,
            customTagId: workTag.id,
            notes: nil,
            location: nil,
            reminder: .weekBefore,
            customReminderDays: nil,
            imageName: nil,
            isFavorite: false,
            createdAt: Date()
        )

        events = [event1, event2, event3, event4]

        let quote1 = Quote(id: UUID(), text: "Every day is a new opportunity.", author: "Unknown", isFavorite: true)
        let quote2 = Quote(id: UUID(), text: "Happiness is a way of life, not a destination.", author: "Unknown", isFavorite: false)

        quotes = [quote1, quote2]
        saveToUserDefaults()
    }
}
