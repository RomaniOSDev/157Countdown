//
//  EventOrganization.swift
//  157Countdown
//

import Foundation

enum EventListScope: String, CaseIterable, Identifiable {
    case all
    case upcoming
    case past
    case favorites

    var id: String { rawValue }

    var title: String {
        switch self {
        case .all: return "All"
        case .upcoming: return "Upcoming"
        case .past: return "Past"
        case .favorites: return "Favorites"
        }
    }
}

enum EventListSort: String, CaseIterable, Identifiable {
    case dateAscending
    case dateDescending
    case titleAZ
    case daysLeftAscending

    var id: String { rawValue }

    var title: String {
        switch self {
        case .dateAscending: return "Date · soonest first"
        case .dateDescending: return "Date · latest first"
        case .titleAZ: return "Title A–Z"
        case .daysLeftAscending: return "Days left · ascending"
        }
    }
}
