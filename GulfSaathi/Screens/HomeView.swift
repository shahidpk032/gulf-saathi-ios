import SwiftUI

// MARK: - Language Picker (First launch & Settings)
struct LanguagePickerView: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) var dismiss
    let isFirstLaunch: Bool
    @State private var selected: String = "en"

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                if isFirstLaunch {
                    Image("AppLogo")
                        .resizable()
                        .scaledToFill()
                        .frame(width: 72, height: 72)
                        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
                        .padding(.top, 8)
                    Text("Gulf Saathi")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundColor(GS.primary)
                    Text(store.t("choose", fallback: "Choose your language"))
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(GS.ink)
                }

                ForEach(Langs.all) { lang in
                    let isOn = selected == lang.code
                    HStack(spacing: 12) {
                        ZStack {
                            Circle().fill(lang.color).frame(width: 40, height: 40)
                            Text(lang.badge)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(lang.native)
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundColor(GS.ink)
                            if lang.native != lang.english {
                                Text(lang.english)
                                    .font(.system(size: 13))
                                    .foregroundColor(GS.muted)
                            }
                        }
                        Spacer()
                        if isOn {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(GS.primary)
                                .font(.system(size: 20))
                        }
                        Button {
                            Speaker.shared.speak(lang.native, langCode: lang.code)
                        } label: {
                            Image(systemName: "speaker.wave.2.fill")
                                .font(.system(size: 15))
                                .foregroundColor(GS.primary)
                                .frame(width: 38, height: 38)
                                .background(GS.primaryLight)
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(isOn ? GS.primaryLight : GS.surface)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(isOn ? GS.primary : GS.outline, lineWidth: isOn ? 2 : 1)
                    )
                    .contentShape(Rectangle())
                    .onTapGesture { selected = lang.code }
                }

                BigButton(
                    title: L10n.shared.s("cont", lang: selected, fallback: "Continue"),
                    icon: "arrow.right"
                ) {
                    store.update { d in
                        let wasEmpty = d.settings.lang.isEmpty
                        d.settings.lang = selected
                        if wasEmpty {
                            d.settings.homeCurrency = Langs.of(selected).currency
                        }
                    }
                    if !isFirstLaunch { dismiss() }
                }
                .padding(.top, 6)
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle(isFirstLaunch ? "" : store.t("t_lang", fallback: "Language"))
        .onAppear {
            selected = store.data.settings.lang.isEmpty ? "en" : store.data.settings.lang
        }
    }
}

// MARK: - Home Screen
struct HomeTile: Identifiable {
    let id = UUID()
    let route: Route
    let key: String
    let fallback: String
    let icon: String
    let bg: Color
    let fg: Color
}

struct HomeView: View {
    @EnvironmentObject var store: Store
    @ObservedObject var ratesSvc = RatesService.shared
    @Binding var path: NavigationPath
    @State private var showShare = false

    private let tiles: [HomeTile] = [
        HomeTile(route: .work, key: "t_work", fallback: "Work & OT", icon: "briefcase.fill", bg: GS.primaryLight, fg: GS.primary),
        HomeTile(route: .salary, key: "t_salary", fallback: "Salary Check", icon: "banknote.fill", bg: GS.successLight, fg: GS.green),
        HomeTile(route: .rates, key: "t_rates", fallback: "Rates & Gold", icon: "dollarsign.circle.fill", bg: GS.goldLight, fg: GS.goldDark),
        HomeTile(route: .sendhome, key: "t_sendhome", fallback: "Send Home", icon: "arrow.left.arrow.right.circle.fill", bg: GS.goldLight, fg: GS.goldDark),
        HomeTile(route: .money, key: "t_money", fallback: "Spend & Save", icon: "wallet.pass.fill", bg: GS.blueLight, fg: GS.blue),
        HomeTile(route: .split, key: "t_split", fallback: "Split Expenses", icon: "person.3.fill", bg: GS.purpleLight, fg: GS.purple),
        HomeTile(route: .jobs, key: "t_jobs", fallback: "UAE Jobs", icon: "magnifyingglass.circle.fill", bg: GS.blueLight, fg: GS.blue),
        HomeTile(route: .recharge, key: "t_recharge", fallback: "Recharge & Data", icon: "iphone.radiowaves.left.and.right", bg: GS.blueLight, fg: GS.blue),
        HomeTile(route: .flights, key: "t_flights", fallback: "Flights", icon: "airplane.circle.fill", bg: GS.blueLight, fg: GS.blue),
        HomeTile(route: .gratuity, key: "t_calc", fallback: "Gratuity", icon: "function", bg: GS.primaryLight, fg: GS.primary),
        HomeTile(route: .rights, key: "t_rights", fallback: "Labour Rights", icon: "shield.lefthalf.filled", bg: GS.purpleLight, fg: GS.purple),
        HomeTile(route: .checks, key: "t_checks", fallback: "Fine & Visa Check", icon: "checkmark.shield.fill", bg: GS.purpleLight, fg: GS.purple),
        HomeTile(route: .visa, key: "t_visa", fallback: "Overstay Fine", icon: "doc.badge.clock.fill", bg: GS.purpleLight, fg: GS.purple),
        HomeTile(route: .freehelp, key: "t_freehelp", fallback: "Free Help", icon: "lifepreserver.fill", bg: GS.dangerLight, fg: GS.danger),
        HomeTile(route: .help, key: "t_help", fallback: "Emergency", icon: "phone.fill", bg: GS.dangerLight, fg: GS.danger),
        HomeTile(route: .locker, key: "t_locker", fallback: "Doc Locker", icon: "lock.doc.fill", bg: GS.purpleLight, fg: GS.purple),
        HomeTile(route: .cv, key: "t_cv", fallback: "CV Maker", icon: "person.text.rectangle.fill", bg: GS.blueLight, fg: GS.blue),
        HomeTile(route: .loans, key: "t_loans", fallback: "Loans", icon: "person.2.fill", bg: GS.goldLight, fg: GS.goldDark),
        HomeTile(route: .driving, key: "t_driving", fallback: "Driving Test", icon: "car.fill", bg: GS.dangerLight, fg: GS.danger),
        HomeTile(route: .community, key: "t_community", fallback: "Best Places", icon: "hand.thumbsup.fill", bg: GS.successLight, fg: GS.green),
        HomeTile(route: .health, key: "t_health", fallback: "Clinics", icon: "cross.case.fill", bg: GS.dangerLight, fg: GS.danger),
        HomeTile(route: .invite, key: "t_invite", fallback: "Invite Friends", icon: "person.badge.plus.fill", bg: GS.primaryLight, fg: GS.primary),
        HomeTile(route: .lang, key: "t_lang", fallback: "Language", icon: "globe", bg: GS.primaryLight, fg: GS.primary),
        HomeTile(route: .settings, key: "t_settings", fallback: "Settings", icon: "gearshape.fill", bg: GS.bg, fg: GS.ink),
    ]

    private let cols = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                headerBar
                liveRatesBanner
                quickWorkCard
                LazyVGrid(columns: cols, spacing: 10) {
                    ForEach(tiles) { tile in
                        Button {
                            path.append(tile.route)
                        } label: {
                            VStack(spacing: 8) {
                                ZStack {
                                    Circle().fill(tile.bg).frame(width: 44, height: 44)
                                    Image(systemName: tile.icon)
                                        .font(.system(size: 20, weight: .semibold))
                                        .foregroundColor(tile.fg)
                                }
                                Text(store.t(tile.key, fallback: tile.fallback))
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(GS.ink)
                                    .multilineTextAlignment(.center)
                                    .lineLimit(2)
                                    .minimumScaleFactor(0.85)
                            }
                            .frame(maxWidth: .infinity, minHeight: 96)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 10)
                            .background(GS.surface)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .stroke(GS.outline, lineWidth: 1)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationBarHidden(true)
        .refreshable { await RatesService.shared.refresh() }
        .sheet(isPresented: $showShare) {
            ShareSheet(items: ["Gulf Saathi — Free helper app for UAE workers: live AED & Dubai gold rates, overtime & gratuity calculator, UAE worker jobs, recharge packs & labour rights."])
        }
    }

    private var headerBar: some View {
        HStack(spacing: 10) {
            Image("AppLogo")
                .resizable()
                .scaledToFill()
                .frame(width: 42, height: 42)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text("Gulf Saathi")
                    .font(.system(size: 21, weight: .bold))
                    .foregroundColor(GS.primary)
                Text("100% Free UAE Worker Helper")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(GS.muted)
            }
            Spacer()
            Button { showShare = true } label: {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(GS.primary)
                    .frame(width: 38, height: 38)
                    .background(GS.primaryLight)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            Button { path.append(Route.lang) } label: {
                Text(Langs.of(store.data.settings.lang).badge)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .frame(width: 38, height: 38)
                    .background(GS.primary)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
    }

    private var liveRatesBanner: some View {
        let cur = store.data.settings.homeCurrency
        let fx = store.data.rates.rates[cur.lowercased()] ?? 0
        let g22 = GoldMath.perGram(karat: 22, rates: store.data.rates.rates, shopOffset: store.data.settings.shopOffset)
        return Button { path.append(Route.rates) } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("1 AED = \(Formatters.num(fx, 2)) \(cur)")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(.white)
                    Text("Dubai 22K Gold: AED \(Formatters.num(g22, 2))/g")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(GS.gold)
                }
                Spacer()
                if ratesSvc.isRefreshing {
                    ProgressView().tint(.white)
                } else {
                    Image(systemName: "chevron.right")
                        .foregroundColor(.white.opacity(0.85))
                }
            }
            .padding(14)
            .background(
                LinearGradient(colors: [GS.primary, Color(hex: 0x004B43)], startPoint: .leading, endPoint: .trailing)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .buttonStyle(.plain)
    }

    private var quickWorkCard: some View {
        let today = Formatters.todayString()
        let loggedToday = store.data.workDays[today]?.status == .worked
        return GCard {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text(loggedToday ? "Today logged as Worked" : "Log today's shift")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(GS.ink)
                    Text("Track daily hours, overtime & expected salary")
                        .font(.system(size: 12))
                        .foregroundColor(GS.muted)
                }
                Spacer()
                Button {
                    if !loggedToday {
                        store.update { d in
                            d.workDays[today] = WorkDay(
                                date: today,
                                status: .worked,
                                start: d.policy.shiftStart,
                                end: d.policy.shiftEnd,
                                breakMin: d.policy.shiftBreak
                            )
                        }
                    } else {
                        path.append(Route.work)
                    }
                } label: {
                    Text(loggedToday ? "View Log" : "I worked today")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 9)
                        .background(loggedToday ? GS.success : GS.primary)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
    }
}
