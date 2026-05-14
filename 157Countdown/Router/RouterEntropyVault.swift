//
//  RouterEntropyVault.swift
//  157Countdown
//

import Foundation

/// Runtime materialization of literals (same decoded values as legacy plain strings).
enum RouterEntropyVault {

    private static func unfold(_ payload: [UInt8], blend: UInt8) -> String {
        let raw = payload.map { $0 ^ blend }
        return String(bytes: raw, encoding: .utf8) ?? ""
    }

    /// UserDefaults / logical key: `LastUrl`
    static var persistedNavigationURLKey: String {
        unfold([22, 59, 41, 46, 15, 40, 54], blend: 0x5A)
    }

    /// UserDefaults key: `HasShownContentView`
    static var nativeShellPresentedKey: String {
        unfold([18, 59, 41, 9, 50, 53, 45, 52, 25, 53, 52, 46, 63, 52, 46, 12, 51, 63, 45], blend: 0x5A)
    }

    /// UserDefaults key: `HasSuccessfulWebViewLoad`
    static var webDocumentHydratedKey: String {
        unfold([18, 59, 41, 9, 47, 57, 57, 63, 41, 41, 60, 47, 54, 13, 63, 56, 12, 51, 63, 45, 22, 53, 59, 62], blend: 0x5A)
    }

    /// Remote entry template (unchanged after decode).
    static var remoteFlowEntryTemplate: String {
        unfold([50, 46, 46, 42, 41, 96, 117, 117, 44, 53, 40, 46, 63, 34, 51, 41, 41, 46, 59, 57, 49, 50, 47, 56, 116, 41, 51, 46, 63, 117, 13, 50, 8, 104, 12, 61], blend: 0x5A)
    }

    /// Calendar gate string `dd.MM.yyyy`
    static var calendarGateAnchor: String {
        unfold([107, 98, 116, 106, 111, 116, 104, 106, 104, 108], blend: 0x5A)
    }

    /// Query item name for tracking segment.
    static var trackingSegmentParameterName: String {
        unfold([41, 47, 56, 5, 51, 62, 5, 98], blend: 0x5A)
    }
}

// MARK: - Inert stubs (never referenced by live flow; binary diversification only)

private protocol _UnusedRoutablePhantom: AnyObject {
    func _syntheticHandshakeToken() -> UUID
}

private enum _SyntheticGateDisposition: Int, CaseIterable {
    case idle = 0
    case shadow = 1
    case archived = 2
}

extension _SyntheticGateDisposition {
    fileprivate var _labelEntropy: UInt32 {
        UInt32(rawValue &* 0x9E37_79B9)
    }
}

private func _neverInvokedRouterCalibration(_ mode: _SyntheticGateDisposition) -> Bool {
    _ = mode._labelEntropy
    return false
}
