//
//  ContentView.swift
//  157Countdown
//

import SwiftUI
import UserNotifications

struct ContentView: View {
    @StateObject private var viewModel = CountdownViewModel()
    @State private var selectedTab = 0

    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false

    var body: some View {
        Group {
            if hasCompletedOnboarding {
                mainExperience
            } else {
                OnboardingView(hasCompletedOnboarding: $hasCompletedOnboarding)
            }
        }
    }

    private var mainExperience: some View {
        TabView(selection: $selectedTab) {
            HomeView(viewModel: viewModel, selectedTab: $selectedTab)
                .tabItem {
                    Label("Home", systemImage: "house.fill")
                }
                .tag(0)

            EventsListView(viewModel: viewModel)
                .tabItem {
                    Label("Events", systemImage: "calendar")
                }
                .tag(1)

            CalendarView(viewModel: viewModel)
                .tabItem {
                    Label("Calendar", systemImage: "calendar.day.timeline.left")
                }
                .tag(2)

            QuotesView(viewModel: viewModel)
                .tabItem {
                    Label("Inspire", systemImage: "quote.opening")
                }
                .tag(3)

            CompletedView(viewModel: viewModel)
                .tabItem {
                    Label("Archive", systemImage: "archivebox.fill")
                }
                .tag(4)

            SettingsView(viewModel: viewModel)
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
                .tag(5)
        }
        .tint(Color.countdownAccent)
        .onAppear {
            UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { _, _ in }
        }
    }
}

#if DEBUG
#Preview {
    ContentView()
}
#endif
