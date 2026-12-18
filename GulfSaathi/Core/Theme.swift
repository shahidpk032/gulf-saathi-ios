import SwiftUI

/// Exact colour tokens from Android v1.0.9 (GS object). Light theme only.
enum GS {
    static let primary      = Color(hex: 0x00685D)
    static let primaryLight = Color(hex: 0xDDF5ED)
    static let gold         = Color(hex: 0xFFCE65)
    static let goldLight    = Color(hex: 0xFFF2D5)
    static let goldDark     = Color(hex: 0x774804)
    static let bg           = Color(hex: 0xF4F7F8)
    static let surface      = Color.white
    static let outline      = Color(hex: 0xDDE6E8)
    static let ink          = Color(hex: 0x152D35)
    static let muted        = Color(hex: 0x526671)
    static let success      = Color(hex: 0x1B7A43)
    static let successLight = Color(hex: 0xE6F4EA)
    static let danger       = Color(hex: 0xA12B1E)
    static let dangerLight  = Color(hex: 0xFDE8E4)
    static let warning      = Color(hex: 0x7A2E0E)
    static let warningLight = Color(hex: 0xFEF0C7)
    static let blue         = Color(hex: 0x225BA6)
    static let blueLight    = Color(hex: 0xE4EFFF)
    static let purple       = Color(hex: 0x6942A5)
    static let purpleLight  = Color(hex: 0xF0E9FF)
    static let green        = Color(hex: 0x14532D)
    static let orange       = Color(hex: 0xB54708)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}
