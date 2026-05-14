//
//  HomeComponents.swift
//  157Countdown
//

import SwiftUI

// MARK: - Decorative symbols (visual richness without asset catalogs)

struct HomeSymbolBackdrop: View {
    let symbols: [(String, CGFloat, CGFloat, CGFloat)]

    var body: some View {
        ZStack {
            ForEach(Array(symbols.enumerated()), id: \.offset) { _, item in
                Image(systemName: item.0)
                    .font(.system(size: item.1))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                Color.countdownAccent.opacity(0.14),
                                Color.countdownAccent.opacity(0.06)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .rotationEffect(.degrees(Double(item.3)))
                    .offset(x: item.2 * 0.6, y: item.2 * 0.35)
            }
        }
        .allowsHitTesting(false)
    }
}

// MARK: - Widget shell

struct HomeWidgetShell<Content: View>: View {
    let title: String
    let subtitle: String?
    let systemImage: String
    let accentInside: Bool
    @ViewBuilder var content: () -> Content

    init(
        title: String,
        subtitle: String? = nil,
        systemImage: String,
        accentInside: Bool = false,
        @ViewBuilder content: @escaping () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.systemImage = systemImage
        self.accentInside = accentInside
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .font(.title2)
                    .foregroundStyle(accentInside ? Color.white : Color.countdownAccent)
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(accentInside ? Color.white.opacity(0.22) : Color.countdownAccent.opacity(0.14))
                    )
                    .overlay(
                        Circle()
                            .strokeBorder(Color.white.opacity(accentInside ? 0.35 : 0), lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(accentInside ? Color.white : Color.black)
                    if let subtitle {
                        Text(subtitle)
                            .font(.caption)
                            .foregroundStyle(accentInside ? Color.white.opacity(0.88) : Color.secondary)
                            .lineLimit(2)
                    }
                }
                Spacer(minLength: 0)
            }

            content()
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(accentInside ? CountdownDesign.primaryButtonGradient : CountdownDesign.cardGradient())
                .shadow(
                    color: Color.black.opacity(accentInside ? 0.18 : 0.07),
                    radius: accentInside ? 20 : 12,
                    x: 0,
                    y: accentInside ? 10 : 6
                )
                .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    accentInside
                        ? LinearGradient(
                            colors: [Color.white.opacity(0.35), Color.clear],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                        : LinearGradient(
                            colors: [Color.white.opacity(0.95), Color.countdownAccent.opacity(0.12)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                    lineWidth: 1
                )
        )
    }
}

// MARK: - Shortcut chip

struct HomeTabShortcut: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white,
                                    Color.countdownAccent.opacity(0.07)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .stroke(Color.countdownAccent.opacity(0.14), lineWidth: 1)
                        )
                        .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 5)
                        .shadow(color: Color.black.opacity(0.03), radius: 3, x: 0, y: 1)
                        .frame(height: 72)

                    Image(systemName: systemImage)
                        .font(.system(size: 30))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [CountdownDesign.accentGlow, Color.countdownAccent],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .symbolRenderingMode(.hierarchical)
                        .shadow(color: Color.countdownAccent.opacity(0.25), radius: 6, y: 2)
                }

                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.85)
            }
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Orb

struct HomeAccentOrb: View {
    let systemImage: String

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.white.opacity(0.95),
                            CountdownDesign.accentGlow.opacity(0.55),
                            Color.countdownAccent.opacity(0.12)
                        ],
                        center: .center,
                        startRadius: 8,
                        endRadius: 58
                    )
                )
                .frame(width: 112, height: 112)
                .shadow(color: Color.countdownAccent.opacity(0.35), radius: 16, y: 8)
                .shadow(color: Color.black.opacity(0.08), radius: 10, y: 5)

            Image(systemName: systemImage)
                .font(.system(size: 44))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.countdownAccent, CountdownDesign.accentDeep],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .shadow(color: Color.black.opacity(0.12), radius: 4, y: 2)
        }
    }
}
