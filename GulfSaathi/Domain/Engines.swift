import Foundation

// MARK: - Gratuity Engine (UAE Private Sector Law)
enum GratuityEngine {
    static func years(joining: Date, today: Date = Date()) -> Double {
        let days = max(0, Calendar.current.dateComponents([.day], from: joining, to: today).day ?? 0)
        return Double(days) / 365.0
    }

    static func gratuity(basic: Double, years: Double) -> Double {
        guard years >= 1.0, basic > 0 else { return 0.0 }
        let daily = basic / 30.0
        let raw = daily * (21.0 * min(years, 5.0) + 30.0 * max(0.0, years - 5.0))
        return min(raw, 24.0 * basic)
    }
}

// MARK: - Gold Math
enum GoldMath {
    static let troyOzG = 31.1034768
    static let pavanG = 8.0
    static let tolaG = 11.664
    static let karats = [24, 22, 21, 18]
    static let factor: [Int: Double] = [24: 1.0, 22: 0.926, 21: 0.8875, 18: 0.7604]

    static func gold24(xau: Double, shopOffset: Double = 0.0) -> Double {
        guard xau > 0 else { return 0.0 }
        return (1.0 / xau) / troyOzG + shopOffset
    }

    static func perGram(karat: Int, xau: Double, shopOffset: Double = 0.0) -> Double {
        gold24(xau: xau, shopOffset: shopOffset) * (factor[karat] ?? 1.0)
    }

    static func perGram(karat: Int, rates: [String: Double], shopOffset: Double = 0.0) -> Double {
        if let d = rates["dxb\(karat)"], d > 0 {
            return d + shopOffset * (factor[karat] ?? 1.0)
        }
        guard let x = rates["xau"], x > 0 else { return 0.0 }
        return perGram(karat: karat, xau: x, shopOffset: shopOffset)
    }

    static func changePct(now: Double, weekAgo: Double) -> Double? {
        guard weekAgo > 0, now > 0 else { return nil }
        return (now - weekAgo) / weekAgo * 100.0
    }
}

// MARK: - Visa Overstay Engine (AED 50/day after expiry + grace)
struct OverstayResult: Equatable {
    let fineStart: Date
    let days: Int
    let fineAed: Int
}

enum OverstayEngine {
    static let finePerDay = 50

    static func compute(date: Date, graceDays: Int, today: Date = Date()) -> OverstayResult {
        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Asia/Dubai") ?? .current
        let base = cal.startOfDay(for: date)
        let now = cal.startOfDay(for: today)
        let start = cal.date(byAdding: .day, value: 1 + graceDays, to: base) ?? base
        if now >= start {
            let diff = cal.dateComponents([.day], from: start, to: now).day ?? 0
            let days = diff + 1
            return OverstayResult(fineStart: start, days: days, fineAed: days * finePerDay)
        }
        return OverstayResult(fineStart: start, days: 0, fineAed: 0)
    }
}

// MARK: - Salary Check Engine (UAE Labour Law)
struct SalaryCheckInput {
    var basic: Double
    var allowances: Double
    var hoursPerDay: Int = 8
    var otHours: Double = 0
    var nightOtHours: Double = 0
    var restHolidayHours: Double = 0
    var substituteDayGiven: Bool = false
    var received: Double = 0
}

struct SalaryCheckResult {
    let hourly: Double
    let dayWage: Double
    let monthly: Double
    let dayOtHours: Double
    let nightOtHours: Double
    let dayOtPay: Double
    let nightOtPay: Double
    let restHolPay: Double
    let expected: Double
    let received: Double
    let shortfall: Double
    let overpaid: Double
    var isShort: Bool { shortfall > 0.5 }
}

enum SalaryCheck {
    private static func nn(_ v: Double) -> Double { (v.isFinite && v > 0) ? v : 0.0 }

    static func compute(_ i: SalaryCheckInput) -> SalaryCheckResult {
        let basic = nn(i.basic)
        let allow = nn(i.allowances)
        let hpd = Double(min(max(i.hoursPerDay, 1), 12))
        let hourly = basic / 30.0 / hpd
        let dayWage = basic / 30.0
        let ot = nn(i.otHours)
        let night = min(nn(i.nightOtHours), ot)
        let dayOt = ot - night
        let restH = nn(i.restHolidayHours)
        let dayOtPay = dayOt * hourly * 1.25
        let nightOtPay = night * hourly * 1.5
        let restPay = i.substituteDayGiven ? 0.0 : restH * hourly * 1.5
        let monthly = basic + allow
        let expected = monthly + dayOtPay + nightOtPay + restPay
        let rec = nn(i.received)
        let diff = rec > 0 ? expected - rec : 0.0
        return SalaryCheckResult(
            hourly: hourly, dayWage: dayWage, monthly: monthly,
            dayOtHours: dayOt, nightOtHours: night,
            dayOtPay: dayOtPay, nightOtPay: nightOtPay, restHolPay: restPay,
            expected: expected, received: rec,
            shortfall: diff > 0 ? diff : 0.0,
            overpaid: diff < 0 ? -diff : 0.0
        )
    }
}

// MARK: - Overtime & Work Log Engine
struct DayResult {
    var hours: Double = 0
    var normal: Double = 0
    var ot: Double = 0
    var nightOt: Double = 0
    var dayOt: Double = 0
    var payOt: Double = 0
    var isRest: Bool = false
    var isHoliday: Bool = false
    var extra: Double = 0
    var dayPay: Double = 0
}

struct MonthResult {
    let gross: Double
    let daysWorked: Int
    let absentDays: Int
    let absentCut: Double
    let otHours: Double
    let otPay: Double
    let restHolPay: Double
    let expected: Double
}

enum OvertimeEngine {
    static func minutesOf(_ hhmm: String) -> Int {
        let p = hhmm.trimmingCharacters(in: .whitespaces).split(separator: ":")
        guard p.count >= 2, let h = Int(p[0]), let m = Int(p[1]) else { return 0 }
        return min(max(h, 0), 23) * 60 + min(max(m, 0), 59)
    }

    static func computeDay(_ day: WorkDay, policy: PayPolicy) -> DayResult {
        guard day.status == .worked else { return DayResult() }
        let s = minutesOf(day.start)
        var e = minutesOf(day.end)
        if e <= s { e += 1440 }
        let rawMin = max(0, e - s - max(0, day.breakMin))
        let hours = Double(rawMin) / 60.0
        let hpd = Double(max(1, policy.hoursPerDay))
        let normal = min(hours, hpd)
        let ot = max(0.0, hours - hpd)

        // Night OT overlap (22:00 - 04:00)
        var nightMin = 0
        if policy.nightOn && ot > 0 {
            let otStart = s + Int(hpd * 60) + max(0, day.breakMin)
            let otEnd = e
            for m in otStart..<otEnd {
                let mod = m % 1440
                if mod >= 22 * 60 || mod < 4 * 60 { nightMin += 1 }
            }
        }
        let nightOt = min(ot, Double(nightMin) / 60.0)
        let dayOt = max(0.0, ot - nightOt)
        let payOt = dayOt * policy.hourly * policy.otMult + nightOt * policy.hourly * policy.nightMult

        var cal = Calendar(identifier: .gregorian)
        cal.timeZone = TimeZone(identifier: "Asia/Dubai") ?? .current
        let wd = Formatters.parseDate(day.date).map { cal.component(.weekday, from: $0) } ?? 0
        let isRest = policy.restDays.contains(wd)
        let isHol = day.publicHoliday
        var extra = 0.0
        if isHol {
            switch policy.holRule {
            case .day: extra = policy.dayWage * policy.holMult
            case .hour: extra = hours * policy.hourly * policy.holMult
            case .off: extra = 0
            }
        } else if isRest {
            switch policy.restRule {
            case .day: extra = policy.dayWage * policy.restMult
            case .hour: extra = hours * policy.hourly * policy.restMult
            case .off: extra = 0
            }
        }
        return DayResult(
            hours: hours, normal: normal, ot: ot, nightOt: nightOt, dayOt: dayOt,
            payOt: payOt, isRest: isRest, isHoliday: isHol, extra: extra,
            dayPay: policy.dayWage + payOt + extra
        )
    }

    static func computeMonth(prefix: String, days: [String: WorkDay], policy: PayPolicy) -> MonthResult {
        var worked = 0
        var absent = 0
        var otHours = 0.0
        var otPay = 0.0
        var restHolPay = 0.0
        for (dateKey, day) in days where dateKey.hasPrefix(prefix) {
            if day.status == .worked {
                worked += 1
                let r = computeDay(day, policy: policy)
                otHours += r.ot
                otPay += r.payOt
                restHolPay += r.extra
            } else if day.status == .absent {
                absent += 1
            }
        }
        let absentCut = policy.cutAbsent ? Double(absent) * policy.dayWage : 0.0
        let expected = max(0, policy.gross - absentCut + otPay + restHolPay)
        return MonthResult(
            gross: policy.gross, daysWorked: worked, absentDays: absent,
            absentCut: absentCut, otHours: otHours, otPay: otPay,
            restHolPay: restHolPay, expected: expected
        )
    }
}
