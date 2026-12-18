import Foundation
import UIKit
import AppTrackingTransparency
import GoogleMobileAds
import UserMessagingPlatform

/// Halal-safe G-rated AdMob service. One small bottom banner on every screen, NEVER full-screen ads.
final class AdService: ObservableObject {
    static let shared = AdService()
    @Published private(set) var ready = false
    private var flowStarted = false
    private var sdkStarted = false

    static func configure() {
        MobileAds.shared.requestConfiguration.maxAdContentRating = .general
    }

    static func requestConsentThenStart() { shared.begin() }

    private func begin() {
        if flowStarted { return }
        flowStarted = true
        ConsentInformation.shared.requestConsentInfoUpdate(with: RequestParameters()) { [weak self] _ in
            DispatchQueue.main.async {
                ConsentForm.loadAndPresentIfRequired(from: AdService.topViewController()) { _ in
                    DispatchQueue.main.async { self?.askTracking() }
                }
            }
        }
    }

    private func askTracking() {
        if ATTrackingManager.trackingAuthorizationStatus == .notDetermined {
            ATTrackingManager.requestTrackingAuthorization { _ in
                DispatchQueue.main.async { self.startSDK() }
            }
        } else {
            startSDK()
        }
    }

    private func startSDK() {
        guard !sdkStarted else { return }
        guard ConsentInformation.shared.canRequestAds || AdConfig.usingTestIDs else { return }
        sdkStarted = true
        AdService.configure()
        MobileAds.shared.start { [weak self] _ in
            DispatchQueue.main.async { self?.ready = true }
        }
    }

    static func topViewController() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let win = scenes.flatMap { $0.windows }.first { $0.isKeyWindow } ?? scenes.first?.windows.first
        var vc = win?.rootViewController
        while let p = vc?.presentedViewController { vc = p }
        return vc
    }
}
