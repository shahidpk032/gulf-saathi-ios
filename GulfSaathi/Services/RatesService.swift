import Foundation

final class RatesService: ObservableObject {
    static let shared = RatesService()
    @Published var isRefreshing = false

    private let primaryURL = "https://cdn.jsdelivr.net/npm/@fawazahmed0/currency-api@%@/v1/currencies/aed.json"
    private let fallbackLatestURL = "https://latest.currency-api.pages.dev/v1/currencies/aed.json"
    private let goldURL = "https://gulf-saathi-api.mshahid.workers.dev/gold"
    private let keys: Set<String> = ["xau", "inr", "pkr", "bdt", "npr", "lkr", "php", "egp", "kes", "usd"]

    func refreshIfStale() {
        let now = Int64(Date().timeIntervalSince1970 * 1000)
        let age = now - Store.shared.data.rates.fetchedAt
        if age > 3600_000 || (Store.shared.data.rates.goldTime == 0 && age > 300_000) {
            Task { await refresh() }
        }
    }

    @MainActor
    func refresh() async {
        guard !isRefreshing else { return }
        isRefreshing = true
        defer { isRefreshing = false }

        async let goldTask = fetchGold()
        async let fxTask = fetchFX()
        let (gold, fx) = await (goldTask, fxTask)

        guard gold != nil || fx != nil else { return }

        Store.shared.update { d in
            var merged = fx?.rates ?? d.rates.rates.filter { !$0.key.hasPrefix("dxb") }
            if merged.isEmpty { merged = SeedRates.rates }
            if let g = gold {
                for (k, v) in g.rates { merged[k] = v }
                d.rates.goldTime = g.timeMs
            }
            if let f = fx {
                d.rates.date = f.date
            }
            d.rates.rates = merged
            d.rates.fetchedAt = Int64(Date().timeIntervalSince1970 * 1000)
        }
    }

    private func fetchGold() async -> (rates: [String: Double], timeMs: Int64)? {
        guard let url = URL(string: goldURL) else { return nil }
        var req = URLRequest(url: url, timeoutInterval: 12)
        req.setValue("GulfSaathi-iOS/1.0.9", forHTTPHeaderField: "User-Agent")
        req.setValue("android-app", forHTTPHeaderField: "X-GS-Client")
        guard let (data, resp) = try? await URLSession.shared.data(for: req),
              (resp as? HTTPURLResponse)?.statusCode == 200,
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              (obj["ok"] as? Bool) == true,
              (obj["fallback"] as? Bool) == false,
              let ratesObj = obj["rates"] as? [String: Any] else { return nil }

        var out: [String: Double] = [:]
        for k in [24, 22, 21, 18] {
            guard let v = ratesObj["\(k)"] as? Double, v >= 50, v <= 5000 else { return nil }
            out["dxb\(k)"] = v
        }
        guard out["dxb24"]! > out["dxb22"]!, out["dxb22"]! > out["dxb21"]!, out["dxb21"]! > out["dxb18"]! else { return nil }
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let tStr = obj["rateTime"] as? String ?? ""
        let dt = iso.date(from: tStr) ?? ISO8601DateFormatter().date(from: tStr) ?? Date()
        return (out, Int64(dt.timeIntervalSince1970 * 1000))
    }

    private func fetchFX() async -> (date: String, rates: [String: Double])? {
        for urlStr in [String(format: primaryURL, "latest"), fallbackLatestURL] {
            guard let url = URL(string: urlStr) else { continue }
            var req = URLRequest(url: url, timeoutInterval: 12)
            req.setValue("GulfSaathi-iOS/1.0.9", forHTTPHeaderField: "User-Agent")
            guard let (data, resp) = try? await URLSession.shared.data(for: req),
                  (resp as? HTTPURLResponse)?.statusCode == 200,
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let date = obj["date"] as? String,
                  let aed = obj["aed"] as? [String: Any] else { continue }
            var m: [String: Double] = [:]
            for k in keys {
                if let v = aed[k] as? Double { m[k] = v }
            }
            if m["inr"] != nil && m["xau"] != nil {
                return (date, m)
            }
        }
        return nil
    }
}
