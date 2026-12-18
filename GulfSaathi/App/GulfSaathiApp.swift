import SwiftUI

@main
struct GulfSaathiApp: App {
    @StateObject private var store = Store.shared

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environmentObject(store)
                .preferredColorScheme(.light)
                .environment(\.layoutDirection, store.isRTL ? .rightToLeft : .leftToRight)
                .onAppear {
                    AdService.requestConsentThenStart()
                    RatesService.shared.refreshIfStale()
                }
        }
    }
}
