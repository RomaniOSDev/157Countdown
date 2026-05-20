//
//  CalendarView.swift
//  157Countdown
//

import SwiftUI

struct CalendarView: View {
    @ObservedObject var viewModel: CountdownViewModel

    @State private var monthAnchor = CalendarMonthGrid.startOfMonth(for: Date())
    @State private var selectedDate: Date?
    @State private var navPath = NavigationPath()

    struct SelectedEventNav: Hashable {
        let id: UUID
    }

    private var daysInMonth: [Date?] {
        CalendarMonthGrid.days(forMonthContaining: monthAnchor)
    }

    private var monthYearString: String {
        CalendarMonthGrid.monthYearString(for: monthAnchor)
    }

    private let weekdayLabels = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    var body: some View {
        NavigationStack(path: $navPath) {
            ScrollView {
                VStack(spacing: 24) {
                    Text("Calendar")
                        .font(.largeTitle.bold())
                        .foregroundStyle(
                            LinearGradient(
                                colors: [CountdownDesign.accentGlow, Color.countdownAccent],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .shadow(color: Color.countdownAccent.opacity(0.25), radius: 8, y: 4)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal)

                    calendarBlock

                    selectedDateSection
                }
                .padding(.vertical)
            }
            .countdownScreenBackground()
            .navigationDestination(for: SelectedEventNav.self) { token in
                if let event = viewModel.events.first(where: { $0.id == token.id }) {
                    EventDetailView(viewModel: viewModel, event: event)
                } else {
                    Text("Unavailable")
                        .foregroundStyle(.gray)
                }
            }
        }
    }

    private var calendarBlock: some View {
        VStack(spacing: 12) {
            HStack {
                Button {
                    previousMonth()
                } label: {
                    Image(systemName: "chevron.left.circle.fill")
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(Color.countdownAccent, Color.countdownAccent.opacity(0.22))
                        .font(.title2)
                        .shadow(color: Color.countdownAccent.opacity(0.35), radius: 6, y: 2)
                }

                Spacer()

                Text(monthYearString)
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(.black)

                Spacer()

                Button {
                    nextMonth()
                } label: {
                    Image(systemName: "chevron.right.circle.fill")
                        .symbolRenderingMode(.palette)
                        .foregroundStyle(Color.countdownAccent, Color.countdownAccent.opacity(0.22))
                        .font(.title2)
                        .shadow(color: Color.countdownAccent.opacity(0.35), radius: 6, y: 2)
                }
            }
            .padding(.horizontal, 4)

            HStack {
                ForEach(weekdayLabels, id: \.self) { day in
                    Text(day)
                        .frame(maxWidth: .infinity)
                        .foregroundStyle(.secondary)
                        .font(.caption.weight(.medium))
                }
            }

            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 6) {
                ForEach(daysInMonth.indices, id: \.self) { idx in
                    if let date = daysInMonth[idx] {
                        let hasEvent = viewModel.hasEvent(on: date)
                        let eventCount = viewModel.eventCount(on: date)

                        CalendarDayCell(date: date, hasEvent: hasEvent, eventCount: eventCount)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                selectedDate = date
                            }
                    } else {
                        Color.clear.aspectRatio(1, contentMode: .fit)
                    }
                }
            }
        }
        .padding(18)
        .countdownCardChrome(cornerRadius: 22)
        .padding(.horizontal)
    }

    @ViewBuilder
    private var selectedDateSection: some View {
        if let selectedDate {
            VStack(alignment: .leading, spacing: 12) {
                Text(formattedDate(selectedDate))
                    .font(.headline)
                    .foregroundStyle(.black)
                    .padding(.horizontal)

                ForEach(viewModel.eventsOnDate(selectedDate)) { event in
                    MiniEventCard(event: event, viewModel: viewModel)
                        .onTapGesture {
                            navPath.append(SelectedEventNav(id: event.id))
                        }
                }
            }
            .padding(.top, 8)
        }
    }

    private func previousMonth() {
        monthAnchor = CalendarMonthGrid.shiftMonth(monthAnchor, delta: -1)
    }

    private func nextMonth() {
        monthAnchor = CalendarMonthGrid.shiftMonth(monthAnchor, delta: 1)
    }
}
