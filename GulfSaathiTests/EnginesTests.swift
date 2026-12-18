import XCTest
@testable import GulfSaathi

final class EnginesTests: XCTestCase {
    func testGratuityUnderOneYearIsZero() {
        XCTAssertEqual(GratuityEngine.gratuity(basic: 2000, years: 0.9), 0.0, accuracy: 0.01)
    }

    func testGratuityFirstFiveYears() {
        // 3 years * 21 days * (3000 / 30) = 6300
        XCTAssertEqual(GratuityEngine.gratuity(basic: 3000, years: 3.0), 6300.0, accuracy: 0.01)
    }

    func testGratuityOverFiveYears() {
        // 5*21 + 2*30 = 165 days * (3000 / 30) = 16500
        XCTAssertEqual(GratuityEngine.gratuity(basic: 3000, years: 7.0), 16500.0, accuracy: 0.01)
    }

    func testSalaryCheckShortfall() {
        let res = SalaryCheck.compute(SalaryCheckInput(
            basic: 2400, allowances: 600, hoursPerDay: 8, otHours: 10, nightOtHours: 0,
            restHolidayHours: 0, substituteDayGiven: false, received: 2900
        ))
        // hourly = 2400/30/8 = 10; 10h * 10 * 1.25 = 125; expected = 3125
        XCTAssertEqual(res.expected, 3125.0, accuracy: 0.01)
        XCTAssertTrue(res.isShort)
        XCTAssertEqual(res.shortfall, 225.0, accuracy: 0.01)
    }

    func testOverstayEngine() {
        let cal = Calendar(identifier: .gregorian)
        let exp = cal.date(from: DateComponents(year: 2026, month: 11, day: 1))!
        let today = cal.date(from: DateComponents(year: 2026, month: 12, day: 5))!
        let r = OverstayEngine.compute(date: exp, graceDays: 30, today: today)
        // Nov 1 + 31 days = Dec 2; Dec 2..Dec 5 inclusive = 4 days * 50 = 200
        XCTAssertEqual(r.days, 4)
        XCTAssertEqual(r.fineAed, 200)
    }

    func testGoldMathDubaiRetailRate() {
        let rates = ["dxb24": 330.0, "dxb22": 305.5]
        XCTAssertEqual(GoldMath.perGram(karat: 22, rates: rates), 305.5, accuracy: 0.01)
    }

    func testRechargePacksSortedCheapestPerGbAndNoTourist() {
        let list = RechargePacks.bundled + [
            RechargePack(network: "du", name: "Tourist SIM 10 GB", gb: 10, aed: 49, days: 7, minutes: "", socialGb: 0, note: "Visitor", url: "")
        ]
        let sorted = RechargePacks.sorted(list)
        XCTAssertFalse(sorted.contains { $0.name.contains("Tourist") })
        for i in 1..<sorted.count {
            if let a = sorted[i-1].aedPerGb, let b = sorted[i].aedPerGb {
                XCTAssertLessThanOrEqual(a, b)
            }
        }
    }
}
