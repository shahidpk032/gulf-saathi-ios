import SwiftUI

struct LangInfo: Identifiable, Hashable {
    let code: String
    let native: String
    let english: String
    let badge: String
    let colorHex: UInt32
    let voice: String
    let currency: String
    let rtl: Bool

    var id: String { code }
    var color: Color { Color(hex: colorHex) }
}

enum Langs {
    static let all: [LangInfo] = [
        LangInfo(code: "en", native: "English", english: "English", badge: "EN", colorHex: 0x1F4E79, voice: "en-GB", currency: "INR", rtl: false),
        LangInfo(code: "hi", native: "हिन्दी", english: "Hindi", badge: "हि", colorHex: 0xC2410C, voice: "hi-IN", currency: "INR", rtl: false),
        LangInfo(code: "ur", native: "اردو", english: "Urdu", badge: "ار", colorHex: 0x0B6623, voice: "ur-PK", currency: "PKR", rtl: true),
        LangInfo(code: "ml", native: "മലയാളം", english: "Malayalam", badge: "മ", colorHex: 0xA12B1E, voice: "ml-IN", currency: "INR", rtl: false),
        LangInfo(code: "bn", native: "বাংলা", english: "Bengali", badge: "বা", colorHex: 0x006A4E, voice: "bn-BD", currency: "BDT", rtl: false),
        LangInfo(code: "ne", native: "नेपाली", english: "Nepali", badge: "ने", colorHex: 0xB22234, voice: "ne-NP", currency: "NPR", rtl: false),
        LangInfo(code: "tl", native: "Tagalog", english: "Tagalog", badge: "TL", colorHex: 0x0038A8, voice: "fil-PH", currency: "PHP", rtl: false),
        LangInfo(code: "ta", native: "தமிழ்", english: "Tamil", badge: "த", colorHex: 0x6B2D8C, voice: "ta-IN", currency: "INR", rtl: false),
        LangInfo(code: "ar", native: "العربية", english: "Arabic", badge: "ع", colorHex: 0x7A5F0E, voice: "ar-AE", currency: "EGP", rtl: true),
    ]

    static let currencies = ["INR", "PKR", "BDT", "NPR", "LKR", "PHP", "EGP", "KES", "USD"]

    static func of(_ code: String) -> LangInfo {
        all.first { $0.code == code } ?? all[0]
    }
}

/// Runtime string lookup backed by bundled strings.json (exact parity with Android v1.0.9).
final class L10n: ObservableObject {
    static let shared = L10n()
    private var tables: [String: [String: String]] = [:]

    private init() {
        if let url = Bundle.main.url(forResource: "strings", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode([String: [String: String]].self, from: data) {
            tables = decoded
        }
    }

    func s(_ key: String, lang: String, fallback: String? = nil) -> String {
        let code = lang.isEmpty ? "en" : lang
        if let v = tables[code]?[key], !v.isEmpty { return v }
        if let v = tables["en"]?[key], !v.isEmpty { return v }
        return fallback ?? key
    }
}
