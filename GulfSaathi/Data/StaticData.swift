import Foundation

// MARK: - Recharge & Data Packs (du, e&, Virgin — sorted cheapest AED/GB first, tourist plans hidden)
struct RechargePack: Identifiable, Codable, Equatable {
    var id: String { "\(network)_\(name)" }
    let network: String
    let name: String
    let gb: Double?
    let aed: Double
    let days: Int
    let minutes: String
    let socialGb: Double
    let note: String
    let url: String

    var aedPerGb: Double? {
        guard let gb = gb, gb > 0 else { return nil }
        return aed / gb
    }
}

enum RechargePacks {
    static let networks = ["du", "e&", "Virgin"]
    static let checkedDate = "7 Dec 2026"

    private static let duURL = "https://www.du.ae/dudiscoveryQuickRecharge"
    private static let egoURL = "https://www.eand.ae/en/c/mobile/plans/waselgo.html"
    private static let eflexURL = "https://www.eand.ae/en/c/mobile/plans/rmp/wasel-flexi.html"
    private static let vmURL = "https://www.virginmobile.ae/monthly-plans/"
    private static let vbURL = "https://www.virginmobile.ae/help/data-booster/"

    static let bundled: [RechargePack] = [
        RechargePack(network: "du", name: "du AED 25 recharge", gb: 0.2, aed: 25.0, days: 30, minutes: "", socialGb: 0.2, note: "", url: duURL),
        RechargePack(network: "du", name: "du AED 55 recharge", gb: 0.5, aed: 55.0, days: 30, minutes: "", socialGb: 0.5, note: "", url: duURL),
        RechargePack(network: "du", name: "du AED 110 recharge", gb: 1.1, aed: 110.0, days: 30, minutes: "", socialGb: 1.1, note: "", url: duURL),
        RechargePack(network: "du", name: "du AED 210 recharge", gb: 5.0, aed: 210.0, days: 30, minutes: "", socialGb: 3.0, note: "", url: duURL),
        RechargePack(network: "du", name: "du AED 525 recharge", gb: 25.0, aed: 525.0, days: 30, minutes: "", socialGb: 15.0, note: "", url: duURL),
        RechargePack(network: "e&", name: "WaselGo Small", gb: 0.4, aed: 10.5, days: 7, minutes: "15 Flexi min", socialGb: 0, note: "Up to 400 kbps", url: egoURL),
        RechargePack(network: "e&", name: "WaselGo Medium", gb: 0.75, aed: 26.25, days: 7, minutes: "40 Flexi min", socialGb: 0, note: "", url: egoURL),
        RechargePack(network: "e&", name: "WaselGo Large", gb: 2.0, aed: 52.5, days: 7, minutes: "100 Flexi min", socialGb: 0, note: "", url: egoURL),
        RechargePack(network: "e&", name: "WaselGo Extra Large", gb: 3.5, aed: 78.75, days: 7, minutes: "175 Flexi min", socialGb: 0, note: "", url: egoURL),
        RechargePack(network: "e&", name: "Flexi add-on 500 MB", gb: 0.5, aed: 31.5, days: 28, minutes: "", socialGb: 0, note: "Wasel Flexi", url: eflexURL),
        RechargePack(network: "e&", name: "Flexi add-on 1 GB", gb: 1.0, aed: 52.5, days: 28, minutes: "", socialGb: 0, note: "Wasel Flexi", url: eflexURL),
        RechargePack(network: "e&", name: "Flexi add-on 3 GB", gb: 3.0, aed: 105.0, days: 28, minutes: "", socialGb: 0, note: "Wasel Flexi", url: eflexURL),
        RechargePack(network: "e&", name: "Flexi add-on 6 GB", gb: 6.0, aed: 157.5, days: 28, minutes: "", socialGb: 0, note: "Wasel Flexi", url: eflexURL),
        RechargePack(network: "e&", name: "Flexi add-on 10 GB", gb: 10.0, aed: 210.0, days: 28, minutes: "", socialGb: 0, note: "Wasel Flexi", url: eflexURL),
        RechargePack(network: "e&", name: "Flexi add-on 20 GB", gb: 20.0, aed: 315.0, days: 28, minutes: "", socialGb: 0, note: "Wasel Flexi", url: eflexURL),
        RechargePack(network: "e&", name: "Flexi add-on 50 GB", gb: 50.0, aed: 630.0, days: 28, minutes: "", socialGb: 0, note: "Wasel Flexi", url: eflexURL),
        RechargePack(network: "Virgin", name: "Monthly 3 GB", gb: 3.0, aed: 82.95, days: 30, minutes: "50 local min/SMS", socialGb: 0, note: "", url: vmURL),
        RechargePack(network: "Virgin", name: "Monthly 3 GB + calls", gb: 3.0, aed: 99.75, days: 30, minutes: "100 local + 50 intl min/SMS", socialGb: 0, note: "", url: vmURL),
        RechargePack(network: "Virgin", name: "Monthly 6 GB", gb: 6.0, aed: 124.95, days: 30, minutes: "50 local min/SMS", socialGb: 0, note: "", url: vmURL),
        RechargePack(network: "Virgin", name: "Monthly 10 GB", gb: 10.0, aed: 170.1, days: 30, minutes: "200 local + 100 intl min/SMS", socialGb: 0, note: "", url: vmURL),
        RechargePack(network: "Virgin", name: "Data booster 1 GB", gb: 1.0, aed: 50.0, days: 0, minutes: "", socialGb: 0, note: "Booster", url: vbURL),
        RechargePack(network: "Virgin", name: "Data booster 3 GB", gb: 3.0, aed: 100.0, days: 0, minutes: "", socialGb: 0, note: "Booster", url: vbURL),
        RechargePack(network: "Virgin", name: "Data booster 5 GB", gb: 5.0, aed: 200.0, days: 0, minutes: "", socialGb: 0, note: "Booster", url: vbURL),
    ]

    static func isTourist(_ p: RechargePack) -> Bool {
        let hay = (p.name + " " + p.note + " " + p.url).lowercased()
        return hay.contains("tourist") || hay.contains("visitor")
    }

    static func sorted(_ list: [RechargePack], network: String? = nil) -> [RechargePack] {
        list
            .filter { !isTourist($0) && (network == nil || $0.network == network) }
            .sorted { a, b in
                switch (a.aedPerGb, b.aedPerGb) {
                case let (x?, y?): return x == y ? a.aed < b.aed : x < y
                case (_?, nil): return true
                case (nil, _?): return false
                case (nil, nil): return a.aed < b.aed
                }
            }
    }
}

// MARK: - Official Checks, Exchange Houses, Free Help, Rights, Emergency
struct OfficialLink: Identifiable {
    var id: String { url }
    let title: String
    let subtitle: String
    let url: String
}

enum OfficialChecks {
    static let fines: [OfficialLink] = [
        OfficialLink(title: "Dubai Police Fines", subtitle: "Check & pay traffic fines by plate, license or TC number", url: "https://www.dubaipolice.gov.ae/app/services/fine-payment"),
        OfficialLink(title: "Abu Dhabi TAMM Fines", subtitle: "Abu Dhabi & federal traffic fine enquiry", url: "https://www.tamm.abudhabi/"),
        OfficialLink(title: "Abu Dhabi Police", subtitle: "Official Abu Dhabi Police fine inquiry", url: "https://www.adpolice.gov.ae/"),
    ]
    static let visa: [OfficialLink] = [
        OfficialLink(title: "ICP Smart Services (Federal)", subtitle: "Check Emirates ID, visa validity & overstay across UAE", url: "https://icp.gov.ae/"),
        OfficialLink(title: "GDRFA Dubai", subtitle: "Check Dubai residency visa status & establishment details", url: "https://www.gdrfad.gov.ae/"),
    ]
    static let labour: [OfficialLink] = [
        OfficialLink(title: "MOHRE Official Portal", subtitle: "Check labour card, offer letter, contract & complaints", url: "https://www.mohre.gov.ae/"),
        OfficialLink(title: "MOHRE e-Services", subtitle: "Direct labour contract & salary complaint inquiry", url: "https://eservices.mohre.gov.ae/"),
    ]
}

struct ExchangeHouseItem: Identifiable {
    var id: String { url }
    let name: String
    let note: String
    let url: String
}

enum ExchangeHouses {
    static let all: [ExchangeHouseItem] = [
        ExchangeHouseItem(name: "Al Ansari Exchange", note: "Wide UAE branch network & app transfers", url: "https://alansariexchange.com/"),
        ExchangeHouseItem(name: "LuLu Exchange", note: "LuLu Money app & branches across UAE", url: "https://luluexchange.com/"),
        ExchangeHouseItem(name: "Al Fardan Exchange", note: "AlfaPay app & bank/cash pickup", url: "https://www.alfardanexchange.com/"),
        ExchangeHouseItem(name: "UAE Exchange", note: "Online & branch remittance rates", url: "https://www.uaeexchange.com/"),
    ]
}

struct HelpContact: Identifiable {
    var id: String { "\(name)_\(phone)" }
    let name: String
    let desc: String
    let phone: String
    let category: String
}

enum EmergencyContacts {
    static let emergency: [HelpContact] = [
        HelpContact(name: "Police (Emergency)", desc: "24/7 UAE Police emergency", phone: "999", category: "Emergency"),
        HelpContact(name: "Ambulance", desc: "24/7 Medical emergency", phone: "998", category: "Emergency"),
        HelpContact(name: "Fire / Civil Defence", desc: "24/7 Fire & rescue", phone: "997", category: "Emergency"),
        HelpContact(name: "MOHRE Labour Helpline", desc: "Unpaid salary, passport hold, labour complaints (free)", phone: "600590000", category: "Labour"),
        HelpContact(name: "MOHRE Tawasul / WhatsApp", desc: "Worker rights & legal advice", phone: "80060", category: "Labour"),
        HelpContact(name: "Dubai Police Non-Emergency", desc: "General police enquiries in Dubai", phone: "901", category: "Police"),
    ]

    static let freeHelp: [HelpContact] = [
        HelpContact(name: "MOHRE Free Legal & Salary Help", desc: "File unpaid salary or contract complaint for free (Arabic, English, Hindi, Urdu, Malayalam, Tagalog)", phone: "600590000", category: "Labour"),
        HelpContact(name: "Dubai Foundation for Women & Children", desc: "Free shelter, legal & crisis support", phone: "800111", category: "Crisis"),
        HelpContact(name: "Indian Embassy / PBSK (24/7)", desc: "Pravasi Bharatiya Sahayata Kendra — free worker welfare & legal help", phone: "80046342", category: "Embassy"),
        HelpContact(name: "Pakistan Consulate Dubai", desc: "Community welfare & passport assistance", phone: "043973600", category: "Embassy"),
        HelpContact(name: "Bangladesh Consulate Dubai", desc: "Worker welfare & consular helpline", phone: "042651116", category: "Embassy"),
        HelpContact(name: "Nepal Embassy Abu Dhabi", desc: "Worker welfare & emergency support", phone: "026344767", category: "Embassy"),
        HelpContact(name: "Philippine Consulate Dubai", desc: "MWO / OWWA worker assistance", phone: "042207100", category: "Embassy"),
        HelpContact(name: "Sri Lanka Consulate Dubai", desc: "Labour welfare & consular assistance", phone: "043986535", category: "Embassy"),
    ]
}

struct RightCard: Identifiable {
    let id: Int
    let title: String
    let body: String
    let icon: String
}

enum LabourRightsData {
    static let cards: [RightCard] = [
        RightCard(id: 1, title: "Passport belongs to YOU", body: "Under UAE law, no employer or agent is allowed to keep your passport without your written consent. You can ask for it back anytime or call MOHRE 600590000.", icon: "doc.text.fill"),
        RightCard(id: 2, title: "Zero Recruitment Fees", body: "Employers must pay all UAE visa, work permit, and recruitment costs. Charging workers for a UAE visa or job offer is illegal.", icon: "banknote.fill"),
        RightCard(id: 3, title: "Working Hours & Overtime", body: "Normal work is 8 hours/day (48 hours/week). Overtime pays +25% of basic hourly wage during the day and +50% between 10 PM and 4 AM.", icon: "clock.fill"),
        RightCard(id: 4, title: "Weekly Rest Day & Holidays", body: "You have the right to at least 1 paid rest day per week. Working on your rest day or a public holiday entitles you to a substitute day off or +50% extra pay.", icon: "calendar.badge.checkmark"),
        RightCard(id: 5, title: "Salary On Time (WPS)", body: "Your salary must be paid on time through the Wage Protection System (WPS). If salary is delayed more than 15 days, you can file a confidential MOHRE complaint.", icon: "creditcard.fill"),
        RightCard(id: 6, title: "Annual Leave & Gratuity", body: "After 1 year of service, you earn 30 calendar days of paid annual leave and End-of-Service Gratuity (21 days basic/year for first 5 years, 30 days/year after).", icon: "sun.max.fill"),
        RightCard(id: 7, title: "Midday Break (Summer)", body: "From 15 June to 15 September, outdoor work under direct sunlight is banned from 12:30 PM to 3:00 PM across the UAE.", icon: "thermometer.sun.fill"),
    ]
}

struct AirportCity: Identifiable {
    let code: String
    let city: String
    let country: String
    var id: String { code }
}

enum FlightCities {
    static let uaeOrigins: [AirportCity] = [
        AirportCity(code: "DXB", city: "Dubai", country: "UAE"),
        AirportCity(code: "SHJ", city: "Sharjah", country: "UAE"),
        AirportCity(code: "AUH", city: "Abu Dhabi", country: "UAE"),
    ]
    static let homeDestinations: [AirportCity] = [
        AirportCity(code: "COK", city: "Kochi", country: "India"),
        AirportCity(code: "CCJ", city: "Kozhikode (Calicut)", country: "India"),
        AirportCity(code: "TRV", city: "Thiruvananthapuram", country: "India"),
        AirportCity(code: "CNN", city: "Kannur", country: "India"),
        AirportCity(code: "BOM", city: "Mumbai", country: "India"),
        AirportCity(code: "DEL", city: "Delhi", country: "India"),
        AirportCity(code: "MAA", city: "Chennai", country: "India"),
        AirportCity(code: "HYD", city: "Hyderabad", country: "India"),
        AirportCity(code: "LHE", city: "Lahore", country: "Pakistan"),
        AirportCity(code: "KHI", city: "Karachi", country: "Pakistan"),
        AirportCity(code: "ISB", city: "Islamabad", country: "Pakistan"),
        AirportCity(code: "DAC", city: "Dhaka", country: "Bangladesh"),
        AirportCity(code: "KTM", city: "Kathmandu", country: "Nepal"),
        AirportCity(code: "MNL", city: "Manila", country: "Philippines"),
        AirportCity(code: "CMB", city: "Colombo", country: "Sri Lanka"),
        AirportCity(code: "CAI", city: "Cairo", country: "Egypt"),
    ]
}

struct DrivingQuestion: Identifiable {
    let id: Int
    let question: String
    let options: [String]
    let answerIndex: Int
}

enum DrivingData {
    static let questions: [DrivingQuestion] = [
        DrivingQuestion(id: 1, question: "What is the minimum safe following distance in normal UAE highway conditions?", options: ["1 second", "2 seconds", "5 seconds"], answerIndex: 1),
        DrivingQuestion(id: 2, question: "When approaching a roundabout in the UAE, who has the right of way?", options: ["Vehicles already inside the roundabout", "Vehicles entering from the right", "Larger vehicles"], answerIndex: 0),
        DrivingQuestion(id: 3, question: "What does a flashing amber traffic light mean?", options: ["Speed up to clear the junction", "Proceed with caution and give way", "Stop and wait for green"], answerIndex: 1),
        DrivingQuestion(id: 4, question: "Using a hand-held mobile phone while driving in the UAE carries:", options: ["No fine", "AED 800 fine and 4 black points", "Warning only"], answerIndex: 1),
        DrivingQuestion(id: 5, question: "When must you switch on headlights in the UAE?", options: ["Only on highways", "Between sunset and sunrise, and in fog/dust", "Only when street lights are off"], answerIndex: 1),
        DrivingQuestion(id: 6, question: "On a multi-lane UAE road, the leftmost lane is for:", options: ["Slow trucks", "Overtaking faster traffic", "Parking"], answerIndex: 1),
    ]
    static let steps: [(String, String)] = [
        ("1. Open Traffic File & Eye Test", "Bring Emirates ID & passport copy to an RTA-approved driving institute (EDI, Galadari, Belhasa, DDC, Excellence)."),
        ("2. Theory Classes & Test", "Complete 8 theory lectures (online or in-class) and pass the RTA computer knowledge test."),
        ("3. Practical Training & Yard Test", "Complete 20-40 hours of lessons, then pass smart yard parking (parallel, garage, angle, hill, emergency brake)."),
        ("4. RTA Final Road Test", "Pass the RTA examiner road test and receive your UAE Driving License the same day."),
    ]
}
