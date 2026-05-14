//
//  AppRouter.swift
//  157Countdown
//

import SwiftUI
import UIKit

/// Chooses native shell vs remote document surface; preserves legacy routing semantics.
final class PrimaryWindowFlowCoordinator {

    private var remoteEntryTemplate: String { RouterEntropyVault.remoteFlowEntryTemplate }
    private var calendarGateAnchor: String { RouterEntropyVault.calendarGateAnchor }

    private var resolvedMarketingTitle: String {
        if let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String,
           !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return name.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String,
           !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return name.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return "App"
    }

    private var compactMarketingHandle: String {
        resolvedMarketingTitle.replacingOccurrences(of: " ", with: "")
    }

    private var composedRemoteEntryAddress: String {
        let geo = Locale.current.region?.identifier ?? "XX"
        let subValue = "\(compactMarketingHandle)_\(geo)"
        guard var components = URLComponents(string: remoteEntryTemplate) else {
            return remoteEntryTemplate
        }
        var items = components.queryItems ?? []
        items.append(URLQueryItem(name: RouterEntropyVault.trackingSegmentParameterName, value: subValue))
        components.queryItems = items
        return components.url?.absoluteString ?? remoteEntryTemplate
    }

    func resolveEntryViewController() -> UIViewController {
        let persistence = SessionPreferenceMediator.shared

        if persistence.hasShownContentView {
            return embedNativeShellHost()
        } else {
            if evaluateCalendarGate() {
                if let savedUrlString = persistence.savedUrl,
                   !savedUrlString.isEmpty,
                   URL(string: savedUrlString) != nil {
                    return embedWebSurfaceHost(with: savedUrlString)
                }

                return embedStagingShellHost()
            } else {
                persistence.hasShownContentView = true
                return embedNativeShellHost()
            }
        }
    }

    private func evaluateCalendarGate() -> Bool {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd.MM.yyyy"
        let targetDate = dateFormatter.date(from: calendarGateAnchor) ?? Date()
        let currentDate = Date()

        if currentDate < targetDate {
            return false
        } else {
            return true
        }
    }

    private func embedWebSurfaceHost(with urlString: String) -> UIViewController {
        let webViewContainer = HybridWebDocumentSurface(
            urlString: urlString,
            onFailure: { [weak self] in
                SessionPreferenceMediator.shared.hasShownContentView = true
                self?.pivotToNativeShell()
            },
            onSuccess: {
                SessionPreferenceMediator.shared.hasSuccessfulWebViewLoad = true
            }
        )

        let hostingController = UIHostingController(rootView: webViewContainer)
        hostingController.modalPresentationStyle = .fullScreen
        return hostingController
    }

    private func embedNativeShellHost() -> UIViewController {
        SessionPreferenceMediator.shared.hasShownContentView = true
        let contentView = ContentView()
        let hostingController = UIHostingController(rootView: contentView)
        hostingController.modalPresentationStyle = .fullScreen
        return hostingController
    }

    private func embedStagingShellHost() -> UIViewController {
        let launchView = DeferredLaunchCanvas()
        let launchVC = UIHostingController(rootView: launchView)
        launchVC.modalPresentationStyle = .fullScreen

        probeRemoteEntryEndpoint { [weak self] success, finalURL in
            DispatchQueue.main.async {
                if success, let url = finalURL {
                    self?.pivotToWebSurface(with: url)
                } else {
                    SessionPreferenceMediator.shared.hasShownContentView = true
                    self?.pivotToNativeShell()
                }
            }
        }

        return launchVC
    }

    private func probeRemoteEntryEndpoint(completion: @escaping (Bool, String?) -> Void) {
        let urlToOpenInWebView = composedRemoteEntryAddress
        guard let requestURL = URL(string: urlToOpenInWebView) else {
            completion(false, nil)
            return
        }

        var request = URLRequest(url: requestURL)
        request.httpMethod = "GET"
        request.timeoutInterval = 25

        URLSession.shared.dataTask(with: request) { _, response, error in
            if error != nil {
                completion(false, nil)
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                let code = httpResponse.statusCode
                let isAvailable = (200...299).contains(code)
                completion(isAvailable, isAvailable ? urlToOpenInWebView : nil)
            } else {
                completion(false, nil)
            }
        }.resume()
    }

    private func pivotToNativeShell() {
        let contentVC = embedNativeShellHost()
        performRootCrossfade(contentVC)
    }

    private func pivotToWebSurface(with urlString: String) {
        let webVC = embedWebSurfaceHost(with: urlString)
        performRootCrossfade(webVC)
    }

    private func performRootCrossfade(_ viewController: UIViewController) {
        guard let window = UIApplication.shared.windows.first else {
            return
        }

        UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: {
            window.rootViewController = viewController
        }, completion: nil)
    }
}
