import SwiftUI

// MARK: - Work & Overtime Log
struct WorkLogView: View {
    @EnvironmentObject var store: Store
    @Binding var path: NavigationPath
    @State private var selectedDate = Date()
    @State private var status: DayStatus = .worked
    @State private var startTime = "07:00"
    @State private var endTime = "17:00"
    @State private var breakMin = "60"
    @State private var isHoliday = false

    private var monthPrefix: String { Formatters.monthString(selectedDate) }

    var body: some View {
        let monthRes = OvertimeEngine.computeMonth(prefix: monthPrefix, days: store.data.workDays, policy: store.data.policy)
        ScrollView {
            VStack(spacing: 12) {
                GCard(bg: GS.primaryLight, border: GS.primary.opacity(0.3)) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Month Summary (\(monthPrefix))")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(GS.primary)
                            Text(Formatters.aed(monthRes.expected))
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(GS.ink)
                            Text("Worked: \(monthRes.daysWorked)d  •  OT: \(Formatters.num(monthRes.otHours, 1))h  •  OT Pay: \(Formatters.aed(monthRes.otPay + monthRes.restHolPay))")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(GS.muted)
                        }
                        Spacer()
                    }
                    OutlineButton(title: "Company OT Rules & Salary Setup", icon: "slider.horizontal.3") {
                        path.append(Route.rules)
                    }
                }

                GCard {
                    Text("Log a Day")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(GS.ink)
                    DatePicker("Date", selection: $selectedDate, displayedComponents: .date)
                        .onChange(of: selectedDate) { _ in loadDay() }
                    Picker("Status", selection: $status) {
                        ForEach(DayStatus.allCases) { st in
                            Text(st.rawValue.capitalized).tag(st)
                        }
                    }
                    .pickerStyle(.segmented)

                    if status == .worked {
                        HStack(spacing: 10) {
                            LabeledField(label: "Start (HH:mm)", text: $startTime, placeholder: "07:00")
                            LabeledField(label: "End (HH:mm)", text: $endTime, placeholder: "17:00")
                        }
                        LabeledField(label: "Break (minutes)", text: $breakMin, placeholder: "60", keyboard: .numberPad)
                        Toggle("Public Holiday", isOn: $isHoliday)
                    }

                    BigButton(title: "Save Day", icon: "checkmark.circle.fill") {
                        let key = Formatters.formatDate(selectedDate)
                        store.update { d in
                            d.workDays[key] = WorkDay(
                                date: key, status: status, start: startTime, end: endTime,
                                breakMin: Int(breakMin) ?? 60, publicHoliday: isHoliday
                            )
                        }
                    }
                }

                let recent = store.data.workDays.values
                    .filter { $0.date.hasPrefix(monthPrefix) }
                    .sorted { $0.date > $1.date }
                if !recent.isEmpty {
                    GCard {
                        Text("Logged Days (\(recent.count))")
                            .font(.system(size: 16, weight: .bold))
                        ForEach(recent) { day in
                            let r = OvertimeEngine.computeDay(day, policy: store.data.policy)
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(day.date).font(.system(size: 14, weight: .bold))
                                    Text(day.status == .worked ? "\(day.start)-\(day.end) • \(Formatters.num(r.hours, 1))h (OT \(Formatters.num(r.ot, 1))h)" : day.status.rawValue)
                                        .font(.system(size: 12)).foregroundColor(GS.muted)
                                }
                                Spacer()
                                if day.status == .worked {
                                    Text("+\(Formatters.aed(r.payOt + r.extra))")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(GS.success)
                                }
                            }
                            .padding(.vertical, 4)
                            Divider()
                        }
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle(store.t("t_work", fallback: "Work & Overtime"))
        .onAppear { loadDay() }
    }

    private func loadDay() {
        let key = Formatters.formatDate(selectedDate)
        if let existing = store.data.workDays[key] {
            status = existing.status
            startTime = existing.start
            endTime = existing.end
            breakMin = String(existing.breakMin)
            isHoliday = existing.publicHoliday
        } else {
            status = .worked
            startTime = store.data.policy.shiftStart
            endTime = store.data.policy.shiftEnd
            breakMin = String(store.data.policy.shiftBreak)
            isHoliday = false
        }
    }
}

// MARK: - Company OT Rules
struct CompanyOTRulesView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    @State private var basic = ""
    @State private var allowances = ""
    @State private var hoursPerDay = "8"
    @State private var otMult = "1.25"
    @State private var nightMult = "1.5"
    @State private var nightOn = true
    @State private var salaryDay = "1"

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                GCard {
                    Text("Salary & UAE Overtime Policy")
                        .font(.system(size: 16, weight: .bold))
                    LabeledField(label: "Basic Salary (AED/month)", text: $basic, placeholder: "1500", keyboard: .decimalPad)
                    LabeledField(label: "Allowances (AED/month)", text: $allowances, placeholder: "500", keyboard: .decimalPad)
                    LabeledField(label: "Normal Hours / Day", text: $hoursPerDay, placeholder: "8", keyboard: .numberPad)
                    HStack(spacing: 10) {
                        LabeledField(label: "Day OT Multiplier", text: $otMult, placeholder: "1.25", keyboard: .decimalPad)
                        LabeledField(label: "Night OT Multiplier", text: $nightMult, placeholder: "1.5", keyboard: .decimalPad)
                    }
                    Toggle("Night OT (10 PM – 4 AM)", isOn: $nightOn)
                    LabeledField(label: "Salary Day of Month (1–31, 0 = off)", text: $salaryDay, placeholder: "1", keyboard: .numberPad)
                    BigButton(title: "Save Rules", icon: "checkmark.circle.fill") {
                        store.update { d in
                            d.policy.basic = Double(basic) ?? 0
                            d.policy.allowances = Double(allowances) ?? 0
                            d.policy.hoursPerDay = max(1, min(12, Int(hoursPerDay) ?? 8))
                            d.policy.otMult = Double(otMult) ?? 1.25
                            d.policy.nightMult = Double(nightMult) ?? 1.5
                            d.policy.nightOn = nightOn
                            d.policySet = true
                            d.settings.salaryDay = max(0, min(31, Int(salaryDay) ?? 0))
                        }
                        dismiss()
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Company OT Rules")
        .onAppear {
            let p = store.data.policy
            basic = p.basic > 0 ? Formatters.num(p.basic, 0) : ""
            allowances = p.allowances > 0 ? Formatters.num(p.allowances, 0) : ""
            hoursPerDay = String(p.hoursPerDay)
            otMult = String(p.otMult)
            nightMult = String(p.nightMult)
            nightOn = p.nightOn
            salaryDay = String(store.data.settings.salaryDay)
        }
    }
}

// MARK: - Salary Check & Payslip Verification
struct SalaryCheckView: View {
    @EnvironmentObject var store: Store
    @State private var basic = ""
    @State private var allow = ""
    @State private var otHours = ""
    @State private var nightOt = ""
    @State private var restHours = ""
    @State private var received = ""
    @State private var subDay = false
    @State private var salaryDay = 1

    var body: some View {
        let res = SalaryCheck.compute(SalaryCheckInput(
            basic: Double(basic) ?? 0,
            allowances: Double(allow) ?? 0,
            hoursPerDay: store.data.policy.hoursPerDay,
            otHours: Double(otHours) ?? 0,
            nightOtHours: Double(nightOt) ?? 0,
            restHolidayHours: Double(restHours) ?? 0,
            substituteDayGiven: subDay,
            received: Double(received) ?? 0
        ))

        ScrollView {
            VStack(spacing: 12) {
                GCard {
                    Text("Check Your Payslip (UAE Law)")
                        .font(.system(size: 16, weight: .bold))
                    HStack(spacing: 10) {
                        LabeledField(label: "Basic (AED)", text: $basic, placeholder: "1500", keyboard: .decimalPad)
                        LabeledField(label: "Allowances (AED)", text: $allow, placeholder: "500", keyboard: .decimalPad)
                    }
                    HStack(spacing: 10) {
                        LabeledField(label: "Total OT Hours", text: $otHours, placeholder: "20", keyboard: .decimalPad)
                        LabeledField(label: "Night OT (10PM-4AM)", text: $nightOt, placeholder: "0", keyboard: .decimalPad)
                    }
                    LabeledField(label: "Rest Day / Holiday Hours", text: $restHours, placeholder: "0", keyboard: .decimalPad)
                    Toggle("Substitute day off was given", isOn: $subDay)
                    LabeledField(label: "Salary Actually Received (AED)", text: $received, placeholder: "Optional", keyboard: .decimalPad)
                }

                GCard(bg: res.isShort ? GS.dangerLight : GS.successLight, border: res.isShort ? GS.danger : GS.success) {
                    Text("Expected Total: \(Formatters.aed(res.expected))")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(GS.ink)
                    Text("Basic hourly: \(Formatters.aed(res.hourly))/hr • Day OT (+25%): \(Formatters.aed(res.dayOtPay)) • Night OT (+50%): \(Formatters.aed(res.nightOtPay)) • Rest/Hol: \(Formatters.aed(res.restHolPay))")
                        .font(.system(size: 13))
                        .foregroundColor(GS.muted)
                    if res.received > 0 {
                        if res.isShort {
                            Text("Shortfall: \(Formatters.aed(res.shortfall)) — Ask HR politely or call MOHRE 600590000.")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(GS.danger)
                        } else {
                            Text("Your received salary matches or exceeds UAE law calculation.")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(GS.success)
                        }
                    }
                }

                GCard {
                    Text("Salary-Day Reminder")
                        .font(.system(size: 15, weight: .bold))
                    Stepper("Salary day of month: \(salaryDay == 0 ? "Off" : "\(salaryDay)")", value: $salaryDay, in: 0...31)
                        .onChange(of: salaryDay) { newVal in
                            store.update { $0.settings.salaryDay = newVal }
                        }
                    NoteText(text: "Keep track of your monthly WPS salary day so you spot any delay right away.")
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle(store.t("t_salary", fallback: "Salary Check"))
        .onAppear {
            if basic.isEmpty && store.data.policy.basic > 0 {
                basic = Formatters.num(store.data.policy.basic, 0)
                allow = Formatters.num(store.data.policy.allowances, 0)
            }
            salaryDay = store.data.settings.salaryDay
        }
    }
}

// MARK: - Gratuity Calculator
struct GratuityView: View {
    @EnvironmentObject var store: Store
    @State private var basic = ""
    @State private var joinDate = Calendar.current.date(byAdding: .year, value: -2, to: Date()) ?? Date()

    var body: some View {
        let b = Double(basic) ?? 0
        let yrs = GratuityEngine.years(joining: joinDate, today: Date())
        let grat = GratuityEngine.gratuity(basic: b, years: yrs)

        ScrollView {
            VStack(spacing: 12) {
                GCard {
                    Text("UAE End-of-Service Gratuity")
                        .font(.system(size: 16, weight: .bold))
                    LabeledField(label: "Basic Monthly Salary (AED)", text: $basic, placeholder: "2000", keyboard: .decimalPad)
                    DatePicker("Joining Date", selection: $joinDate, in: ...Date(), displayedComponents: .date)
                    NoteText(text: "UAE private sector law: 21 days basic/year for first 5 years, 30 days/year after 5 years. Cap: 24 months' basic. Under 1 year = AED 0.")
                }

                GCard(bg: GS.primaryLight, border: GS.primary) {
                    Text("Service: \(Formatters.num(yrs, 2)) years")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(GS.primary)
                    Text(Formatters.aed(grat))
                        .font(.system(size: 28, weight: .bold))
                        .foregroundColor(GS.ink)
                    if yrs < 1.0 {
                        Text("You qualify for gratuity once you complete 1 full year of service.")
                            .font(.system(size: 13))
                            .foregroundColor(GS.warning)
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Gratuity Calculator")
        .onAppear {
            if basic.isEmpty && store.data.policy.basic > 0 {
                basic = Formatters.num(store.data.policy.basic, 0)
            }
            if let d = Formatters.parseDate(store.data.joiningDate) {
                joinDate = d
            }
        }
        .onChange(of: joinDate) { newDate in
            store.update { $0.joiningDate = Formatters.formatDate(newDate) }
        }
    }
}
