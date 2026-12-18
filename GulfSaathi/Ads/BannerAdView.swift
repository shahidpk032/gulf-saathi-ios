import SwiftUI
import UIKit
import GoogleMobileAds

/// Owner rule: ONE small adaptive banner pinned at the bottom of EVERY screen.
/// Reserved height (>= 50pt) prevents layout jumps and guarantees no button is ever overlapped.
struct AdBannerSlot: View {
    @ObservedObject var ads = AdService.shared

    var body: some View {
        let width = max(320, UIScreen.main.bounds.width)
        let size = currentOrientationAnchoredAdaptiveBanner(width: width)
        ZStack {
            Color.white
            if ads.ready {
                BannerContainer(adSize: size)
                    .frame(width: size.size.width, height: size.size.height)
            }
        }
        .frame(height: max(50, size.size.height))
        .frame(maxWidth: .infinity)
        .overlay(Rectangle().fill(GS.outline).frame(height: 1), alignment: .top)
        .accessibilityLabel("Advertisement")
    }
}

private struct BannerContainer: UIViewRepresentable {
    let adSize: AdSize

    func makeUIView(context: Context) -> BannerView {
        let b = BannerView(adSize: adSize)
        b.adUnitID = AdConfig.bannerUnitID
        b.rootViewController = AdService.topViewController()
        let req = Request()
        let extras = Extras()
        extras.additionalParameters = ["npa": "1"]
        req.register(extras)
        b.load(req)
        return b
    }

    func updateUIView(_ b: BannerView, context: Context) {
        if b.rootViewController == nil {
            b.rootViewController = AdService.topViewController()
        }
    }
}
