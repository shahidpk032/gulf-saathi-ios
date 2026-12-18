import Foundation

/// AdMob IDs live in ONE place: Config/Base.xcconfig
///   ADMOB_APP_ID         -> Info.plist GADApplicationIdentifier
///   ADMOB_BANNER_UNIT_ID -> Info.plist GSBannerUnitID
enum AdConfig {
    static let googleTestAppID = "ca-app-pub-3940256099942544~1458002511"
    static let googleTestBannerID = "ca-app-pub-3940256099942544/2934735716"

    static var appID: String { Bundle.main.object(forInfoDictionaryKey: "GADApplicationIdentifier") as? String ?? "" }
    static var bannerUnitID: String {
        let v = Bundle.main.object(forInfoDictionaryKey: "GSBannerUnitID") as? String ?? ""
        return v.isEmpty || v.contains("$(") ? googleTestBannerID : v
    }
    static var usingTestIDs: Bool { appID == googleTestAppID || bannerUnitID == googleTestBannerID }
}
