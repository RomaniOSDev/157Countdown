//
//  Event+LabelDisplay.swift
//  157Countdown
//

import Foundation

extension Event {
    /// When set, overrides preset category for icon, title, and filtering.
    var usesCustomTag: Bool { customTagId != nil }

    func displayIcon(customTags: [CustomTag]) -> String {
        if let id = customTagId,
           let tag = customTags.first(where: { $0.id == id }) {
            return tag.icon
        }
        return category.icon
    }

    func displayLabel(customTags: [CustomTag]) -> String {
        if let id = customTagId,
           let tag = customTags.first(where: { $0.id == id }) {
            return tag.name
        }
        return category.rawValue
    }

    func matches(filter: EventListFilter, customTags: [CustomTag]) -> Bool {
        switch filter {
        case .all:
            return true
        case .preset(let cat):
            return customTagId == nil && category == cat
        case .custom(let id):
            return customTagId == id
        }
    }
}
