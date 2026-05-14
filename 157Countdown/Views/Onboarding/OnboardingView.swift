//
//  OnboardingView.swift
//  157Countdown
//

import SwiftUI

struct OnboardingView: View {
    @Binding var hasCompletedOnboarding: Bool

    @State private var page = 0

    private let pages = OnboardingPage.pages

    var body: some View {
        ZStack {
            CountdownDesign.screenBackground
                .ignoresSafeArea()

            VStack(spacing: 0) {
                TabView(selection: $page) {
                    ForEach(pages.indices, id: \.self) { index in
                        OnboardingPageContent(data: pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .always))
                .tint(Color.countdownAccent)
                .animation(.easeInOut, value: page)

                bottomBar
                    .padding(.horizontal, 22)
                    .padding(.bottom, 32)
                    .padding(.top, 12)
            }
        }
    }

    private var bottomBar: some View {
        VStack(spacing: 16) {
            if page < pages.count - 1 {
                HStack {
                    Button("Skip") {
                        finish()
                    }
                    .font(.body.weight(.medium))
                    .foregroundStyle(.secondary)

                    Spacer()

                    Button {
                        withAnimation(.spring(response: 0.35)) {
                            page += 1
                        }
                    } label: {
                        Text("Next")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(minWidth: 120)
                            .padding(.vertical, 14)
                            .padding(.horizontal, 28)
                            .background(CountdownDesign.primaryButtonGradient)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .shadow(color: Color.countdownAccent.opacity(0.45), radius: 12, y: 6)
                    }
                    .buttonStyle(.plain)
                }
            } else {
                Button {
                    finish()
                } label: {
                    Text("Get started")
                        .font(.headline)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(CountdownDesign.primaryButtonGradient)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .shadow(color: Color.countdownAccent.opacity(0.45), radius: 14, y: 7)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func finish() {
        hasCompletedOnboarding = true
    }
}

// MARK: - Page model

private enum OnboardingPage {
    struct Item {
        let centerSystemImage: String
        let title: String
        let subtitle: String
        let heroSymbols: [(name: String, size: CGFloat, x: CGFloat, y: CGFloat, rotation: Double)]
    }

    static let pages: [Item] = [
        Item(
            centerSystemImage: "calendar.badge.clock",
            title: "Count down to what matters",
            subtitle: "Create events, see days left at a glance, and keep every important date in one calm place.",
            heroSymbols: [
                ("calendar", 120, -40, -30, -8),
                ("hourglass", 88, 90, 50, 12),
                ("star.fill", 64, -70, 80, -15),
                ("gift.fill", 72, 100, -20, 6)
            ]
        ),
        Item(
            centerSystemImage: "calendar.day.timeline.left",
            title: "See the full picture",
            subtitle: "Browse your timeline, open the month view, and archive what’s already behind you — all offline.",
            heroSymbols: [
                ("calendar.day.timeline.left", 110, 50, -40, 5),
                ("calendar.badge.clock", 84, -80, 60, -10),
                ("archivebox.fill", 76, 70, 70, 8),
                ("mappin.and.ellipse", 58, -60, -50, -5)
            ]
        ),
        Item(
            centerSystemImage: "quote.opening",
            title: "Stay inspired",
            subtitle: "Save favorite quotes, shuffle a new thought anytime, and start each day with a little spark.",
            heroSymbols: [
                ("quote.opening", 100, 0, -50, 0),
                ("text.quote", 78, -95, 40, -12),
                ("sparkles", 70, 95, 30, 15),
                ("heart.fill", 56, -50, 90, -8)
            ]
        )
    ]
}

// MARK: - Page layout

private struct OnboardingPageContent: View {
    let data: OnboardingPage.Item

    var body: some View {
        VStack(spacing: 24) {
            Spacer(minLength: 24)

            ZStack {
                ForEach(Array(data.heroSymbols.enumerated()), id: \.offset) { _, sym in
                    Image(systemName: sym.name)
                        .font(.system(size: sym.size))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    Color.countdownAccent.opacity(0.35),
                                    Color.countdownAccent.opacity(0.1)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .rotationEffect(.degrees(sym.rotation))
                        .offset(x: sym.x, y: sym.y)
                }

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                CountdownDesign.accentGlow.opacity(0.35),
                                Color.countdownAccent.opacity(0.08),
                                Color.clear
                            ],
                            center: .center,
                            startRadius: 20,
                            endRadius: 120
                        )
                    )
                    .frame(width: 220, height: 220)
                    .allowsHitTesting(false)

                Image(systemName: data.centerSystemImage)
                    .font(.system(size: 72))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [CountdownDesign.accentGlow, Color.countdownAccent],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.countdownAccent.opacity(0.35), radius: 16, y: 8)
            }
            .frame(height: 260)

            VStack(spacing: 12) {
                Text(data.title)
                    .font(.title.bold())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.primary)

                Text(data.subtitle)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 8)
            }

            Spacer(minLength: 40)
        }
        .padding(.horizontal, 28)
    }
}

#if DEBUG
#Preview {
    OnboardingView(hasCompletedOnboarding: .constant(false))
}
#endif
