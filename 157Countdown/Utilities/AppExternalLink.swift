//
//  AppExternalLink.swift
//  157Countdown
//

import Foundation

/// Legal and policy URLs. Replace with production endpoints before release.
enum AppExternalLink: String, CaseIterable {
    case privacyPolicy
    case termsOfUse

    var url: URL? {
        switch self {
        case .privacyPolicy:
            URL(string: "https://www.termsfeed.com/live/faa1b7a9-9748-48b2-bd9d-21d604c181e3")
        case .termsOfUse:
            URL(string: "https://www.termsfeed.com/live/288738b8-35d8-49a8-a579-b848cc5edf73")
        }
    }

    /// Row title in Settings (English UI).
    var settingsTitle: String {
        switch self {
        case .privacyPolicy:
            return "Privacy Policy"
        case .termsOfUse:
            return "Terms of Use"
        }
    }
}
