import Foundation
import SwiftUI

final class Store: ObservableObject {
    static let shared = Store()
    @Published var data: AppData

    private let fileURL: URL

    private init() {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        fileURL = dir.appendingPathComponent("gulf_saathi_data.json")
        if let raw = try? Data(contentsOf: fileURL),
           let decoded = try? JSONDecoder().decode(AppData.self, from: raw) {
            self.data = decoded
        } else {
            self.data = AppData()
        }
    }

    func update(_ transform: (inout AppData) -> Void) {
        var copy = data
        transform(&copy)
        data = copy
        save()
    }

    func save() {
        if let encoded = try? JSONEncoder().encode(data) {
            try? encoded.write(to: fileURL, options: [.atomic, .completeFileProtection])
        }
    }

    func t(_ key: String, fallback: String? = nil) -> String {
        L10n.shared.s(key, lang: data.settings.lang, fallback: fallback)
    }

    var isRTL: Bool {
        Langs.of(data.settings.lang).rtl
    }

    var lockerDir: URL {
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            .appendingPathComponent("LockerPrivate", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            var values = URLResourceValues()
            values.isExcludedFromBackup = true
            var mutableDir = dir
            try? mutableDir.setResourceValues(values)
        }
        return dir
    }

    func exportJSONString() -> String {
        guard let encoded = try? JSONEncoder().encode(data),
              let s = String(data: encoded, encoding: .utf8) else { return "{}" }
        return s
    }
}
