import Foundation

enum DayStatus: String, Codable, CaseIterable, Identifiable {
    case worked = "WORKED"
    case rest = "REST"
    case leave = "LEAVE"
    case sick = "SICK"
    case absent = "ABSENT"
    case holiday = "HOLIDAY"
    var id: String { rawValue }
}

enum OtBase: String, Codable, CaseIterable, Identifiable {
    case basic = "BASIC"
    case gross = "GROSS"
    case hourly = "HOURLY"
    var id: String { rawValue }
}

enum ExtraRule: String, Codable, CaseIterable, Identifiable {
    case day = "DAY"
    case hour = "HOUR"
    case off = "OFF"
    var id: String { rawValue }
}

struct WorkDay: Codable, Equatable, Identifiable {
    var id: String { date }
    var date: String
    var status: DayStatus = .worked
    var start: String = "07:00"
    var end: String = "17:00"
    var breakMin: Int = 60
    var publicHoliday: Bool = false
}

struct PayPolicy: Codable, Equatable {
    var basic: Double = 0.0
    var allowances: Double = 0.0
    var hoursPerDay: Int = 8
    var otBase: OtBase = .basic
    var hourlyRate: Double = 0.0
    var daysDivisor: Int = 30
    var otMult: Double = 1.25
    var nightOn: Bool = true
    var nightMult: Double = 1.5
    var restRule: ExtraRule = .day
    var restMult: Double = 1.5
    var holRule: ExtraRule = .day
    var holMult: Double = 1.5
    var restDays: [Int] = [6] // 1=Sun..7=Sat (6 = Friday)
    var cutAbsent: Bool = true
    var shiftStart: String = "07:00"
    var shiftEnd: String = "17:00"
    var shiftBreak: Int = 60

    var base: Double {
        switch otBase {
        case .basic: return basic
        case .gross: return basic + allowances
        case .hourly: return basic
        }
    }
    var hourly: Double {
        let div = Double(max(1, daysDivisor))
        let hpd = Double(max(1, hoursPerDay))
        return otBase == .hourly ? hourlyRate : base / div / hpd
    }
    var dayWage: Double {
        let div = Double(max(1, daysDivisor))
        return otBase == .hourly ? hourlyRate * Double(max(1, hoursPerDay)) : base / div
    }
    var gross: Double { basic + allowances }
    var lawHourly: Double { basic / 30.0 / Double(max(1, hoursPerDay)) }
}

struct AppSettings: Codable, Equatable {
    var lang: String = ""
    var name: String = ""
    var homeCurrency: String = "INR"
    var shopOffset: Double = 0.0
    var rechargeReminder: Bool = false
    var dailyRates: Bool = true
    var salaryDay: Int = 0
    var voterId: String = UUID().uuidString
}

struct Spend: Codable, Identifiable, Equatable {
    var id: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    var date: String
    var amount: Double
    var category: String
    var note: String = ""
}

struct Transfer: Codable, Identifiable, Equatable {
    var id: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    var date: String
    var aed: Double
    var rate: Double
    var currency: String
    var to: String = ""
}

struct SavingsGoal: Codable, Equatable {
    var name: String = ""
    var target: Double = 0.0
    var baseSaved: Double = 0.0
}

struct RateAlert: Codable, Identifiable, Equatable {
    var id: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    var type: String // "fx" | "gold"
    var currency: String = "INR"
    var karat: Int = 22
    var cond: String = "above" // "above" | "below"
    var value: Double
    var enabled: Bool = true
    var lastFiredDate: String = ""
}

struct Loan: Codable, Identifiable, Equatable {
    var id: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    var name: String
    var amount: Double
    var date: String
    var direction: String // "lent" | "borrowed"
    var paid: Bool = false
}

struct CvProfile: Codable, Equatable {
    var name: String = ""
    var job: String = ""
    var years: Int = 3
    var countries: [String] = ["UAE"]
    var skills: [String] = []
    var languages: [String] = ["English"]
    var phone: String = ""
}

struct LockerDoc: Codable, Identifiable, Equatable {
    var id: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    var type: String
    var number: String = ""
    var expiry: String = ""
    var fileName: String = ""
    var createdAt: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
}

struct RatesSnapshot: Codable, Equatable {
    var date: String = "2026-12-18"
    var rates: [String: Double] = SeedRates.rates
    var weekAgo: [String: Double] = [:]
    var fetchedAt: Int64 = 0
    var goldTime: Int64 = 0
}

struct VisaInfo: Codable, Equatable {
    var kind: String = "expired"
    var date: String = ""
    var grace: Int = 30
}

struct MyJobPost: Codable, Identifiable, Equatable {
    var id: String
    var title: String
    var area: String
    var status: String = "pending"
    var at: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
}

struct QuizStats: Codable, Equatable {
    var streak: Int = 0
    var lastDay: String = ""
    var todayCount: Int = 0
    var mockScores: [Int] = []
}

struct LocalSplitExpense: Codable, Identifiable, Equatable {
    var id: String = UUID().uuidString
    var descr: String
    var amountAed: Double
    var paidBy: String
    var splitAmong: [String]
    var date: String = Formatters.todayString()
}

struct LocalSplitGroup: Codable, Identifiable, Equatable {
    var id: String = UUID().uuidString
    var name: String
    var inviteCode: String = String(UUID().uuidString.prefix(6)).uppercased()
    var members: [String]
    var expenses: [LocalSplitExpense] = []
}

struct SplitSession: Codable, Equatable {
    var token: String = ""
    var userId: String = ""
    var email: String = ""
    var name: String = ""
    var isSignedIn: Bool { !token.isEmpty }
}

struct AppData: Codable, Equatable {
    var settings: AppSettings = AppSettings()
    var policy: PayPolicy = PayPolicy()
    var policySet: Bool = false
    var workDays: [String: WorkDay] = [:]
    var salaryReceived: [String: Double] = [:]
    var joiningDate: String = ""
    var workTimerStart: Int64 = 0
    var spends: [Spend] = []
    var transfers: [Transfer] = []
    var goal: SavingsGoal = SavingsGoal()
    var alerts: [RateAlert] = []
    var loans: [Loan] = []
    var cv: CvProfile = CvProfile()
    var docs: [LockerDoc] = []
    var quiz: QuizStats = QuizStats()
    var rates: RatesSnapshot = RatesSnapshot()
    var visa: VisaInfo = VisaInfo()
    var myPosts: [MyJobPost] = []
    var splitGroups: [LocalSplitGroup] = []
    var splitSession: SplitSession = SplitSession()
}

enum SeedRates {
    static let date = "2026-12-18"
    static let rates: [String: Double] = [
        "xau": 0.000101,
        "inr": 23.10,
        "pkr": 75.80,
        "bdt": 32.60,
        "npr": 36.90,
        "lkr": 80.50,
        "php": 15.90,
        "egp": 13.45,
        "kes": 35.10,
        "usd": 0.2723,
    ]
}
