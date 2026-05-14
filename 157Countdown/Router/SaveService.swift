//
//  SaveService.swift
//  157Countdown
//

import Foundation

/// Mirrors `LastUrl` as `URL` in `UserDefaults` (same key as string channel).
struct URLBookmarkSlot {

    static var lastUrl: URL? {
        get { UserDefaults.standard.url(forKey: RouterEntropyVault.persistedNavigationURLKey) }
        set { UserDefaults.standard.set(newValue, forKey: RouterEntropyVault.persistedNavigationURLKey) }
    }
}
