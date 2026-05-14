//
//  CountdownDesign.swift
//  157Countdown
//

import SwiftUI

/// Shared gradients, shadows, and surfaces for visual depth across the app.
enum CountdownDesign {

    static let accentDeep = Color(red: 0.85, green: 0.15, blue: 0.0)
    static let accentGlow = Color(red: 1.0, green: 0.42, blue: 0.18)

    /// Full-screen soft backdrop (white → warm tint → subtle orange wash).
    static var screenBackground: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color.white,
                    Color(red: 1.0, green: 0.98, blue: 0.97),
                    Color.countdownAccent.opacity(0.07)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            RadialGradient(
                colors: [
                    Color.countdownAccent.opacity(0.18),
                    Color.countdownAccent.opacity(0.04),
                    Color.clear
                ],
                center: UnitPoint(x: 0.92, y: -0.05),
                startRadius: 10,
                endRadius: 340
            )

            RadialGradient(
                colors: [
                    accentGlow.opacity(0.12),
                    Color.clear
                ],
                center: UnitPoint(x: 0.08, y: 0.85),
                startRadius: 20,
                endRadius: 260
            )
        }
    }

    /// Raised card: white center, slight warmth at bottom edge (volume).
    static func cardGradient(accentBottom: Bool = false) -> LinearGradient {
        LinearGradient(
            colors: accentBottom
                ? [
                    Color.white,
                    Color(red: 1.0, green: 0.99, blue: 0.98),
                    Color.countdownAccent.opacity(0.06)
                ]
                : [
                    Color.white,
                    Color(white: 0.995),
                    Color(red: 0.98, green: 0.98, blue: 0.99)
                ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    /// Primary action fill (orange depth).
    static var primaryButtonGradient: LinearGradient {
        LinearGradient(
            colors: [accentGlow, Color.countdownAccent, accentDeep],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    /// Secondary outline / ghost surfaces.
    static var subtleStrokeGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color.countdownAccent.opacity(0.45),
                Color.countdownAccent.opacity(0.15)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}

// MARK: - Shadow stacks (layered depth)

extension View {
    /// Soft lift — cards, rows.
    func countdownShadowLift(radius: CGFloat = 12, y: CGFloat = 6) -> some View {
        self
            .shadow(color: Color.black.opacity(0.07), radius: radius, x: 0, y: y)
            .shadow(color: Color.black.opacity(0.03), radius: 4, x: 0, y: 2)
    }

    /// Stronger emphasis — hero tiles, featured blocks.
    func countdownShadowElevated() -> some View {
        self
            .shadow(color: Color.countdownAccent.opacity(0.22), radius: 20, x: 0, y: 10)
            .shadow(color: Color.black.opacity(0.08), radius: 14, x: 0, y: 6)
            .shadow(color: Color.black.opacity(0.04), radius: 4, x: 0, y: 2)
    }

    /// Compact chip / small card.
    func countdownShadowSoft() -> some View {
        self
            .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
            .shadow(color: Color.black.opacity(0.03), radius: 2, x: 0, y: 1)
    }

    /// Inner highlight edge (light “lip” on top).
    func countdownInnerHighlight(cornerRadius: CGFloat) -> some View {
        overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0.95),
                            Color.white.opacity(0.35),
                            Color.clear
                        ],
                        startPoint: .topLeading,
                        endPoint: UnitPoint(x: 0.55, y: 0.45)
                    ),
                    lineWidth: 1
                )
        )
    }

    /// Full-screen chromed background behind scroll content.
    func countdownScreenBackground() -> some View {
        background(
            CountdownDesign.screenBackground
                .ignoresSafeArea()
        )
    }

    /// Standard elevated card shell.
    func countdownCardChrome(
        cornerRadius: CGFloat = 16,
        accentBottomEdge: Bool = false
    ) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(CountdownDesign.cardGradient(accentBottom: accentBottomEdge))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.9),
                                Color.countdownAccent.opacity(0.08)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .countdownInnerHighlight(cornerRadius: cornerRadius)
            .countdownShadowLift()
    }
}
