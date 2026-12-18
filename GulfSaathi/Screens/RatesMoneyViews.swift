import SwiftUI

// MARK: - Live AED Exchange Rates, Dubai Gold Rate & Rate Alerts
struct RatesView: View {
    @EnvironmentObject var store: Store
    @ObservedObject var ratesSvc = RatesService.shared
    @State private var aedAmount = "1000"
    @State private var alertTarget = ""
    @State private var alertCond = "above"

    var body: some View {
        let cur = store.data.settings.homeCurrency
        let rates = store.data.rates.rates
        let fx = rates[cur.lowercased()] ?? 0
        let amt = Double(aedAmount) ?? 0
        let isLiveDubaiGold = store.data.rates.goldTime > 0

        ScrollView {
            VStack(spacing: 12) {
                GCard(bg: GS.primary, border: GS.primary) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("1 AED = \(Formatters.num(fx, 3)) \(cur)")
                                .font(.system(size: 24, weight: .bold))
                                .foregroundColor(.white)
                            Text("Updated: \(store.data.rates.date)")
                                .font(.system(size: 12))
                                .foregroundColor(.white.opacity(0.85))
                        }
                        Spacer()
                        Button {
                            Task { await RatesService.shared.refresh() }
                        } label: {
                            if ratesSvc.isRefreshing {
                                ProgressView().tint(.white)
                            } else {
                                Image(systemName: "arrow.clockwise")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(8)
                                    .background(Color.white.opacity(0.18))
                                    .clipShape(Circle())
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Langs.currencies, id: \.self) { c in
                                Button {
                                    store.update { $0.settings.homeCurrency = c }
                                } label: {
                                    Text(c)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(c == cur ? GS.primary : .white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(c == cur ? GS.gold : Color.white.opacity(0.16))
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                GCard {
                    Text("Quick Converter")
                        .font(.system(size: 16, weight: .bold))
                    LabeledField(label: "Amount in AED", text: $aedAmount, placeholder: "1000", keyboard: .decimalPad)
                    Text("\(Formatters.num(amt, 0)) AED = \(Formatters.num(amt * fx, 2)) \(cur)")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(GS.primary)
                }

                GCard(bg: GS.goldLight, border: GS.gold) {
                    HStack {
                        Text("Dubai Gold Rate (AED / gram)")
                            .font(.system(size: 16, weight: .bold))
                            .foregroundColor(GS.goldDark)
                        Spacer()
                        Text(isLiveDubaiGold ? "Live Dubai" : "Market Est.")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(isLiveDubaiGold ? GS.success : GS.muted)
                            .clipShape(Capsule())
                    }
                    HStack(spacing: 8) {
                        ForEach(GoldMath.karats, id: \.self) { k in
                            let p = GoldMath.perGram(karat: k, rates: rates, shopOffset: store.data.settings.shopOffset)
                            VStack(spacing: 4) {
                                Text("\(k)K")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundColor(GS.goldDark)
                                Text(Formatters.num(p, 1))
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(GS.ink)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(GS.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        }
                    }
                    let g22 = GoldMath.perGram(karat: 22, rates: rates, shopOffset: store.data.settings.shopOffset)
                    Text("22K 1 Pavan (8g): \(Formatters.aed(g22 * GoldMath.pavanG))  •  1 Tola (11.664g): \(Formatters.aed(g22 * GoldMath.tolaG))")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(GS.goldDark)
                }

                GCard {
                    Text("Rate Alerts (\(cur))")
                        .font(.system(size: 16, weight: .bold))
                    HStack(spacing: 10) {
                        LabeledField(label: "Alert when 1 AED is", text: $alertTarget, placeholder: Formatters.num(fx, 2), keyboard: .decimalPad)
                        Picker("", selection: $alertCond) {
                            Text("Above").tag("above")
                            Text("Below").tag("below")
                        }
                        .pickerStyle(.segmented)
                        .frame(width: 140)
                    }
                    BigButton(title: "Add Rate Alert", icon: "bell.badge.fill") {
                        if let v = Double(alertTarget), v > 0 {
                            store.update { d in
                                d.alerts.append(RateAlert(type: "fx", currency: cur, cond: alertCond, value: v))
                            }
                            alertTarget = ""
                        }
                    }
                    ForEach(store.data.alerts) { al in
                        let live = rates[al.currency.lowercased()] ?? 0
                        let hit = (al.cond == "above" && live >= al.value) || (al.cond == "below" && live > 0 && live <= al.value)
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("1 AED \(al.cond) \(Formatters.num(al.value, 2)) \(al.currency)")
                                    .font(.system(size: 14, weight: .bold))
                                Text(hit ? "TARGET REACHED (Now \(Formatters.num(live, 2)))" : "Watching (Now \(Formatters.num(live, 2)))")
                                    .font(.system(size: 12))
                                    .foregroundColor(hit ? GS.success : GS.muted)
                            }
                            Spacer()
                            Button {
                                store.update { d in d.alerts.removeAll { $0.id == al.id } }
                            } label: {
                                Image(systemName: "trash").foregroundColor(GS.danger)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Rates & Dubai Gold")
        .onAppear { RatesService.shared.refreshIfStale() }
    }
}

// MARK: - Cheapest Way to Send Money Home
struct SendHomeView: View {
    @EnvironmentObject var store: Store
    @Environment(\.openURL) var openURL
    @State private var aedText = "1000"

    var body: some View {
        let cur = store.data.settings.homeCurrency
        let fx = store.data.rates.rates[cur.lowercased()] ?? 0
        let aed = Double(aedText) ?? 1000

        ScrollView {
            VStack(spacing: 12) {
                GCard(bg: GS.goldLight, border: GS.gold) {
                    Text("Mid-Market Reference Rate")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(GS.goldDark)
                    Text("1 AED ≈ \(Formatters.num(fx, 3)) \(cur)")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(GS.ink)
                    LabeledField(label: "Amount to Send (AED)", text: $aedText, placeholder: "1000", keyboard: .decimalPad)
                    Text("Reference value: \(Formatters.num(aed * fx, 2)) \(cur)")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(GS.primary)
                    NoteText(text: "Compare transfer fee + exchange rate together before sending. Small fee differences can save AED 15–30 every month.")
                }

                SectionLabel(text: "Official UAE Exchange Houses")
                ForEach(ExchangeHouses.all) { xh in
                    GCard {
                        HStack {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(xh.name).font(.system(size: 16, weight: .bold))
                                Text(xh.note).font(.system(size: 13)).foregroundColor(GS.muted)
                            }
                            Spacer()
                            Button {
                                if let u = URL(string: xh.url) { openURL(u) }
                            } label: {
                                Text("Check Rate")
                                    .font(.system(size: 13, weight: .bold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(GS.primary)
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Send Money Home")
    }
}

// MARK: - Spend, Send-Home & Savings Tracker
struct MoneyView: View {
    @EnvironmentObject var store: Store
    @State private var tab = 0
    @State private var spendAmt = ""
    @State private var spendCat = "Food"
    @State private var spendNote = ""
    @State private var sendAed = ""
    @State private var sendTo = ""
    @State private var goalName = ""
    @State private var goalTarget = ""

    private let categories = ["Food", "Bedspace", "Transport", "Mobile", "Medical", "Other"]

    var body: some View {
        let month = Formatters.monthString()
        let monthSpend = store.data.spends.filter { $0.date.hasPrefix(month) }.reduce(0) { $0 + $1.amount }
        let monthSent = store.data.transfers.filter { $0.date.hasPrefix(month) }.reduce(0) { $0 + $1.aed }

        ScrollView {
            VStack(spacing: 12) {
                Picker("Section", selection: $tab) {
                    Text("Spend").tag(0)
                    Text("Sent Home").tag(1)
                    Text("Savings").tag(2)
                }
                .pickerStyle(.segmented)

                if tab == 0 {
                    GCard(bg: GS.blueLight, border: GS.blue.opacity(0.3)) {
                        Text("This Month Spend (\(month))").font(.system(size: 13, weight: .bold)).foregroundColor(GS.blue)
                        Text(Formatters.aed(monthSpend)).font(.system(size: 24, weight: .bold))
                    }
                    GCard {
                        LabeledField(label: "Amount (AED)", text: $spendAmt, placeholder: "25", keyboard: .decimalPad)
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 8) {
                                ForEach(categories, id: \.self) { c in
                                    ChipPill(label: c, selected: spendCat == c) { spendCat = c }
                                }
                            }
                        }
                        LabeledField(label: "Note (optional)", text: $spendNote, placeholder: "Lunch / Metro")
                        BigButton(title: "Add Expense", icon: "plus.circle.fill") {
                            if let a = Double(spendAmt), a > 0 {
                                store.update { d in
                                    d.spends.insert(Spend(date: Formatters.todayString(), amount: a, category: spendCat, note: spendNote), at: 0)
                                }
                                spendAmt = ""; spendNote = ""
                            }
                        }
                    }
                    ForEach(store.data.spends.prefix(20)) { sp in
                        GCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(sp.category) \(sp.note.isEmpty ? "" : "• " + sp.note)").font(.system(size: 14, weight: .bold))
                                    Text(sp.date).font(.system(size: 12)).foregroundColor(GS.muted)
                                }
                                Spacer()
                                Text(Formatters.aed(sp.amount)).font(.system(size: 15, weight: .bold)).foregroundColor(GS.danger)
                            }
                        }
                    }
                } else if tab == 1 {
                    let cur = store.data.settings.homeCurrency
                    let rate = store.data.rates.rates[cur.lowercased()] ?? 0
                    GCard(bg: GS.successLight, border: GS.success.opacity(0.3)) {
                        Text("Sent Home This Month").font(.system(size: 13, weight: .bold)).foregroundColor(GS.green)
                        Text(Formatters.aed(monthSent)).font(.system(size: 24, weight: .bold))
                    }
                    GCard {
                        LabeledField(label: "Amount Sent (AED)", text: $sendAed, placeholder: "1000", keyboard: .decimalPad)
                        LabeledField(label: "Recipient (e.g. Family)", text: $sendTo, placeholder: "Home")
                        BigButton(title: "Log Transfer", icon: "paperplane.fill") {
                            if let a = Double(sendAed), a > 0 {
                                store.update { d in
                                    d.transfers.insert(Transfer(date: Formatters.todayString(), aed: a, rate: rate, currency: cur, to: sendTo), at: 0)
                                }
                                sendAed = ""; sendTo = ""
                            }
                        }
                    }
                    ForEach(store.data.transfers.prefix(20)) { tr in
                        GCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(tr.to.isEmpty ? "Home Transfer" : tr.to).font(.system(size: 14, weight: .bold))
                                    Text("\(tr.date) • \(Formatters.num(tr.aed * tr.rate, 0)) \(tr.currency)").font(.system(size: 12)).foregroundColor(GS.muted)
                                }
                                Spacer()
                                Text(Formatters.aed(tr.aed)).font(.system(size: 15, weight: .bold)).foregroundColor(GS.success)
                            }
                        }
                    }
                } else {
                    GCard {
                        Text("Savings Goal").font(.system(size: 16, weight: .bold))
                        LabeledField(label: "Goal Name", text: $goalName, placeholder: "Home / Family / Emergency")
                        LabeledField(label: "Target Amount (AED)", text: $goalTarget, placeholder: "10000", keyboard: .decimalPad)
                        BigButton(title: "Save Goal", icon: "checkmark.circle.fill") {
                            store.update { d in
                                d.goal.name = goalName
                                d.goal.target = Double(goalTarget) ?? 0
                            }
                        }
                        if store.data.goal.target > 0 {
                            let totalSent = store.data.transfers.reduce(0) { $0 + $1.aed }
                            let pct = min(1.0, totalSent / store.data.goal.target)
                            ProgressView(value: pct).tint(GS.primary)
                            Text("\(Formatters.aed(totalSent)) of \(Formatters.aed(store.data.goal.target)) (\(Int(pct * 100))%)")
                                .font(.system(size: 13, weight: .semibold)).foregroundColor(GS.primary)
                        }
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Spend & Send Home")
        .onAppear {
            goalName = store.data.goal.name
            goalTarget = store.data.goal.target > 0 ? Formatters.num(store.data.goal.target, 0) : ""
        }
    }
}

// MARK: - Personal Loans (Lent / Borrowed)
struct LoansView: View {
    @EnvironmentObject var store: Store
    @State private var name = ""
    @State private var amount = ""
    @State private var direction = "lent"

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                GCard {
                    Text("Track Borrowed / Lent Money").font(.system(size: 16, weight: .bold))
                    Picker("Type", selection: $direction) {
                        Text("I Lent").tag("lent")
                        Text("I Borrowed").tag("borrowed")
                    }
                    .pickerStyle(.segmented)
                    LabeledField(label: "Friend / Person Name", text: $name, placeholder: "Name")
                    LabeledField(label: "Amount (AED)", text: $amount, placeholder: "200", keyboard: .decimalPad)
                    BigButton(title: "Save Entry", icon: "plus.circle.fill") {
                        if let a = Double(amount), a > 0, !name.trimmingCharacters(in: .whitespaces).isEmpty {
                            store.update { d in
                                d.loans.insert(Loan(name: name, amount: a, date: Formatters.todayString(), direction: direction), at: 0)
                            }
                            name = ""; amount = ""
                        }
                    }
                }
                ForEach(store.data.loans) { loan in
                    GCard {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(loan.name).font(.system(size: 15, weight: .bold))
                                Text("\(loan.direction == "lent" ? "You lent" : "You borrowed") • \(loan.date)")
                                    .font(.system(size: 12)).foregroundColor(GS.muted)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 4) {
                                Text(Formatters.aed(loan.amount))
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundColor(loan.paid ? GS.muted : (loan.direction == "lent" ? GS.success : GS.danger))
                                Button(loan.paid ? "Paid" : "Mark Paid") {
                                    store.update { d in
                                        if let idx = d.loans.firstIndex(where: { $0.id == loan.id }) {
                                            d.loans[idx].paid.toggle()
                                        }
                                    }
                                }
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(GS.primary)
                            }
                        }
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Loans")
    }
}
