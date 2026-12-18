import Foundation

struct WorkerJob: Identifiable, Codable, Equatable {
    let id: String
    let title: String
    let category: String
    let company: String
    let area: String
    let details: String
    let whatsapp: String
    let email: String
    let phone: String
    let createdAtMs: Int64
}

struct CommunityPlace: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    var votes: Int
}

final class GulfSaathiAPI {
    static let shared = GulfSaathiAPI()
    static let baseURL = "https://gulf-saathi-api.mshahid.workers.dev"

    static let jobCategories = ["All", "Driver", "Helper", "Electrician", "Plumber", "Mason", "Carpenter", "Welder", "Painter", "Security", "Cleaner", "Cook", "Other"]
    static let placeCategories = ["Mess / Food", "Bedspace", "Exchange", "Clinic", "Driving School", "Tailor / Salon"]
    static let uaeAreas = ["Al Quoz", "Deira", "Sonapur / Muhaisnah", "Jebel Ali", "Al Nahda", "Sharjah Industrial", "Musaffah", "Ajman", "Other"]

    private func makeRequest(_ path: String, method: String = "GET", body: [String: Any]? = nil, token: String? = nil) -> URLRequest? {
        guard let url = URL(string: Self.baseURL + path) else { return nil }
        var req = URLRequest(url: url, timeoutInterval: 15)
        req.httpMethod = method
        req.setValue("GulfSaathi-iOS/1.0.9", forHTTPHeaderField: "User-Agent")
        req.setValue("android-app", forHTTPHeaderField: "X-GS-Client")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = token, !token.isEmpty {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body = body {
            req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        }
        return req
    }

    func fetchJobs(category: String) async -> (jobs: [WorkerJob], error: String?) {
        var path = "/v1/jobs?limit=30"
        if !category.isEmpty && category != "All",
           let enc = category.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
            path += "&category=\(enc)"
        }
        guard let req = makeRequest(path) else { return ([], "Invalid URL") }
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            guard (200...299).contains(code),
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let arr = obj["jobs"] as? [[String: Any]] else {
                return ([], "Server error (\(code))")
            }
            let jobs = arr.compactMap { j -> WorkerJob? in
                guard let id = j["id"] as? String, let title = j["title"] as? String else { return nil }
                return WorkerJob(
                    id: id,
                    title: title,
                    category: j["category"] as? String ?? "Other",
                    company: j["company"] as? String ?? "",
                    area: j["area"] as? String ?? "UAE",
                    details: j["details"] as? String ?? "",
                    whatsapp: j["whatsapp"] as? String ?? "",
                    email: j["email"] as? String ?? "",
                    phone: j["phone"] as? String ?? "",
                    createdAtMs: (j["created_at"] as? Int64) ?? Int64(Date().timeIntervalSince1970 * 1000)
                )
            }
            return (jobs, nil)
        } catch {
            return ([], "Offline or connection failed")
        }
    }

    func submitJob(title: String, company: String, category: String, area: String, details: String, whatsapp: String, email: String, phone: String) async -> Result<String, Error> {
        let body: [String: Any] = [
            "title": title, "company": company, "category": category, "area": area,
            "details": details, "whatsapp": whatsapp, "email": email, "phone": phone, "website": ""
        ]
        guard let req = makeRequest("/v1/jobs/submit", method: "POST", body: body) else {
            return .failure(NSError(domain: "GS", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid request"]))
        }
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            let obj = (try? JSONSerialization.jsonObject(with: data) as? [String: Any]) ?? [:]
            if (200...299).contains(code), let id = obj["id"] as? String {
                return .success(id)
            }
            let msg = obj["error"] as? String ?? "Could not submit job (HTTP \(code))"
            return .failure(NSError(domain: "GS", code: code, userInfo: [NSLocalizedDescriptionKey: msg]))
        } catch {
            return .failure(error)
        }
    }

    func reportJob(jobId: String, reason: String) async -> Bool {
        guard let req = makeRequest("/v1/report", method: "POST", body: ["jobId": jobId, "reason": reason]) else { return false }
        guard let (_, resp) = try? await URLSession.shared.data(for: req) else { return false }
        return (200...299).contains((resp as? HTTPURLResponse)?.statusCode ?? 0)
    }

    func fetchPlaces(category: String, area: String) async -> [CommunityPlace] {
        let c = category.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let a = area.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        guard let req = makeRequest("/v1/places?category=\(c)&area=\(a)"),
              let (data, resp) = try? await URLSession.shared.data(for: req),
              (200...299).contains((resp as? HTTPURLResponse)?.statusCode ?? 0),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let arr = obj["places"] as? [[String: Any]] else { return [] }
        return arr.compactMap { p in
            guard let id = p["id"] as? String, let name = p["name"] as? String else { return nil }
            return CommunityPlace(id: id, name: name, votes: p["votes"] as? Int ?? 0)
        }
    }

    func votePlace(placeId: String, voterId: String) async -> Bool {
        guard let req = makeRequest("/v1/votes", method: "POST", body: ["placeId": placeId, "voterId": voterId]),
              let (_, resp) = try? await URLSession.shared.data(for: req) else { return false }
        return (200...299).contains((resp as? HTTPURLResponse)?.statusCode ?? 0)
    }

    func suggestPlace(name: String, category: String, area: String) async -> Bool {
        guard let req = makeRequest("/v1/places/submit", method: "POST", body: ["name": name, "category": category, "area": area]),
              let (_, resp) = try? await URLSession.shared.data(for: req) else { return false }
        return (200...299).contains((resp as? HTTPURLResponse)?.statusCode ?? 0)
    }

    // MARK: - Email-Code Auth (Brevo via Worker)
    func requestEmailCode(email: String) async -> Result<Void, Error> {
        guard let req = makeRequest("/v1/auth/request", method: "POST", body: ["email": email]) else {
            return .failure(NSError(domain: "GS", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid email"]))
        }
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let code = (resp as? HTTPURLResponse)?.statusCode ?? 0
            if (200...299).contains(code) { return .success(()) }
            let obj = (try? JSONSerialization.jsonObject(with: data) as? [String: Any]) ?? [:]
            return .failure(NSError(domain: "GS", code: code, userInfo: [NSLocalizedDescriptionKey: obj["error"] as? String ?? "Failed to send code"]))
        } catch {
            return .failure(error)
        }
    }

    func verifyEmailCode(email: String, code: String, name: String) async -> Result<SplitSession, Error> {
        guard let req = makeRequest("/v1/auth/verify", method: "POST", body: ["email": email, "code": code, "name": name]) else {
            return .failure(NSError(domain: "GS", code: 1, userInfo: [NSLocalizedDescriptionKey: "Invalid request"]))
        }
        do {
            let (data, resp) = try await URLSession.shared.data(for: req)
            let status = (resp as? HTTPURLResponse)?.statusCode ?? 0
            let obj = (try? JSONSerialization.jsonObject(with: data) as? [String: Any]) ?? [:]
            if (200...299).contains(status),
               let token = obj["token"] as? String,
               let user = obj["user"] as? [String: Any] {
                return .success(SplitSession(
                    token: token,
                    userId: user["id"] as? String ?? "",
                    email: user["email"] as? String ?? email,
                    name: user["name"] as? String ?? name
                ))
            }
            return .failure(NSError(domain: "GS", code: status, userInfo: [NSLocalizedDescriptionKey: obj["error"] as? String ?? "Invalid code"]))
        } catch {
            return .failure(error)
        }
    }

    func signOut(token: String) async {
        guard let req = makeRequest("/v1/split/signout", method: "POST", body: [:], token: token) else { return }
        _ = try? await URLSession.shared.data(for: req)
    }
}
