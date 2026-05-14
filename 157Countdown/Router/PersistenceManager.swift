//
//  PersistenceManager.swift
//  157Countdown
//

import Foundation

final class SessionPreferenceMediator {
    static let shared = SessionPreferenceMediator()

    private var savedUrlKey: String { RouterEntropyVault.persistedNavigationURLKey }
    private var hasShownContentViewKey: String { RouterEntropyVault.nativeShellPresentedKey }
    private var hasSuccessfulWebViewLoadKey: String { RouterEntropyVault.webDocumentHydratedKey }

    var savedUrl: String? {
        get {
            if let url = URLBookmarkSlot.lastUrl {
                return url.absoluteString
            }
            return UserDefaults.standard.string(forKey: savedUrlKey)
        }
        set {
            if let urlString = newValue {
                UserDefaults.standard.set(urlString, forKey: savedUrlKey)
                if let url = URL(string: urlString) {
                    URLBookmarkSlot.lastUrl = url
                }
            } else {
                UserDefaults.standard.removeObject(forKey: savedUrlKey)
                URLBookmarkSlot.lastUrl = nil
            }
        }
    }

    var hasShownContentView: Bool {
        get { UserDefaults.standard.bool(forKey: hasShownContentViewKey) }
        set { UserDefaults.standard.set(newValue, forKey: hasShownContentViewKey) }
    }

    var hasSuccessfulWebViewLoad: Bool {
        get { UserDefaults.standard.bool(forKey: hasSuccessfulWebViewLoadKey) }
        set { UserDefaults.standard.set(newValue, forKey: hasSuccessfulWebViewLoadKey) }
    }

    private init() {}
}
