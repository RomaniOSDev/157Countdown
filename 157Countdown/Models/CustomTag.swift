//
//  CustomTag.swift
//  157Countdown
//

import Foundation

struct CustomTag: Identifiable, Codable, Hashable {
    let id: UUID
    var name: String
    var icon: String

    init(id: UUID = UUID(), name: String, icon: String = "tag.fill") {
        self.id = id
        self.name = name
        self.icon = icon
    }
}

/// Built-in presets, custom tag by id, or no filter.
enum EventListFilter: Equatable, Hashable {
    case all
    case preset(EventCategory)
    case custom(UUID)

    var storageToken: String {
        switch self {
        case .all: return "all"
        case .preset(let cat): return "preset:\(cat.rawValue)"
        case .custom(let id): return "custom:\(id.uuidString)"
        }
    }

    init(storageToken: String) {
        if storageToken == "all" || storageToken.isEmpty {
            self = .all
            return
        }
        if storageToken.hasPrefix("preset:"),
           let raw = storageToken.split(separator: ":", maxSplits: 1).last,
           let cat = EventCategory(rawValue: String(raw)) {
            self = .preset(cat)
            return
        }
        if storageToken.hasPrefix("custom:"),
           let raw = storageToken.split(separator: ":", maxSplits: 1).last,
           let id = UUID(uuidString: String(raw)) {
            self = .custom(id)
            return
        }
        self = .all
    }
}
