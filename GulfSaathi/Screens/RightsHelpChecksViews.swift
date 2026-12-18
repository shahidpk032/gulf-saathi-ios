import SwiftUI

// MARK: - Voice Labour Rights Cards
struct RightsView: View {
    @EnvironmentObject var store: Store
    @ObservedObject var speaker = Speaker.shared

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                NoteText(text: "Tap the speaker icon on any card to hear your UAE labour rights read aloud in your language.")
                ForEach(LabourRightsData.cards) { card in
                    GCard {
                        HStack(alignment: .top, spacing: 10) {
                            Image(systemName: card.icon)
                                .font(.system(size: 20))
                                .foregroundColor(GS.primary)
                                .frame(width: 34, height: 34)
                                .background(GS.primaryLight)
                                .clipShape(Circle())
                            VStack(alignment: .leading, spacing: 4) {
                                Text(card.title).font(.system(size: 16, weight: .bold)).foregroundColor(GS.ink)
                                Text(card.body).font(.system(size: 14)).foregroundColor(GS.muted)
                            }
                            Spacer()
                            Button {
                                Speaker.shared.speak("\(card.title). \(card.body)", langCode: store.data.settings.lang)
                            } label: {
                                Image(systemName: "speaker.wave.2.fill")
                                    .foregroundColor(.white)
                                    .frame(width: 38, height: 38)
                                    .background(GS.primary)
                                    .clipShape(Circle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("UAE Labour Rights")
        .onDisappear { Speaker.shared.stop() }
    }
}

// MARK: - Official Fine, Visa & MOHRE Checks
struct OfficialChecksView: View {
    @Environment(\.openURL) var openURL

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                linkSection("Traffic & Police Fines", OfficialChecks.fines)
                linkSection("Visa & Emirates ID Status", OfficialChecks.visa)
                linkSection("MOHRE Labour Card & Contract", OfficialChecks.labour)
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Fine & Visa Check")
    }

    @ViewBuilder
    private func linkSection(_ title: String, _ items: [OfficialLink]) -> some View {
        SectionLabel(text: title)
        ForEach(items) { item in
            GCard {
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.title).font(.system(size: 15, weight: .bold))
                        Text(item.subtitle).font(.system(size: 12)).foregroundColor(GS.muted)
                    }
                    Spacer()
                    Button {
                        if let u = URL(string: item.url) { openURL(u) }
                    } label: {
                        Text("Open")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(GS.primary)
                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

// MARK: - Visa & Overstay Fine Calculator
struct VisaOverstayView: View {
    @EnvironmentObject var store: Store
    @State private var expiryDate = Date()
    @State private var grace = 30

    var body: some View {
        let res = OverstayEngine.compute(date: expiryDate, graceDays: grace, today: Date())

        ScrollView {
            VStack(spacing: 12) {
                GCard {
                    Text("UAE Visa Overstay Fine Calculator").font(.system(size: 16, weight: .bold))
                    DatePicker("Visa Expiry / Cancellation Date", selection: $expiryDate, displayedComponents: .date)
                    SectionLabel(text: "Grace Period (days)")
                    HStack(spacing: 8) {
                        ForEach([0, 30, 60, 90, 180], id: \.self) { g in
                            ChipPill(label: g == 0 ? "None" : "\(g)d", selected: grace == g) { grace = g }
                        }
                    }
                    NoteText(text: "Standard UAE overstay fine is AED 50 per day starting the day after your grace period ends (weekends included).")
                }

                GCard(bg: res.days > 0 ? GS.dangerLight : GS.successLight, border: res.days > 0 ? GS.danger : GS.success) {
                    if res.days > 0 {
                        Text("Overstay: \(res.days) days").font(.system(size: 15, weight: .bold)).foregroundColor(GS.danger)
                        Text("Estimated Fine: AED \(res.fineAed)").font(.system(size: 24, weight: .bold)).foregroundColor(GS.ink)
                    } else {
                        Text("No Overstay Fine Yet").font(.system(size: 18, weight: .bold)).foregroundColor(GS.success)
                        Text("Fines would start on \(Formatters.formatDate(res.fineStart)) if not renewed/exited.")
                            .font(.system(size: 13)).foregroundColor(GS.muted)
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Visa & Overstay")
    }
}

// MARK: - Free Help Directory
struct FreeHelpView: View {
    @Environment(\.openURL) var openURL
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                NoteText(text: "Free official worker helplines & embassies in the UAE. Tap Call to dial directly.")
                ForEach(EmergencyContacts.freeHelp) { c in
                    contactCard(c, openURL: openURL)
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Free Help Directory")
    }
}

// MARK: - Emergency Contacts
struct EmergencyHelpView: View {
    @Environment(\.openURL) var openURL
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(EmergencyContacts.emergency) { c in
                    contactCard(c, openURL: openURL, danger: c.category == "Emergency")
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Emergency Numbers")
    }
}

// MARK: - Health & Clinic Finder
struct HealthFinderView: View {
    @Environment(\.openURL) var openURL
    private let queries = [
        ("Nearest Affordable Clinic", "clinic near me"),
        ("24-Hour Pharmacy", "24 hour pharmacy near me"),
        ("Government Hospital", "government hospital near me"),
        ("Dental Clinic", "dental clinic near me"),
    ]
    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                GCard {
                    Text("Find Nearby Medical Care").font(.system(size: 16, weight: .bold))
                    ForEach(queries, id: \.0) { label, q in
                        OutlineButton(title: label, icon: "mappin.and.ellipse") {
                            let enc = q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "clinic"
                            if let u = URL(string: "http://maps.apple.com/?q=\(enc)") { openURL(u) }
                        }
                    }
                    NoteText(text: "Always keep your Emirates ID and medical insurance card photo in your Document Locker.")
                }
                BigButton(title: "Call Ambulance (998)", icon: "phone.fill", color: GS.danger) {
                    if let u = URL(string: "tel://998") { openURL(u) }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Health & Clinics")
    }
}

@ViewBuilder
private func contactCard(_ c: HelpContact, openURL: OpenURLAction, danger: Bool = false) -> some View {
    GCard {
        HStack {
            VStack(alignment: .leading, spacing: 3) {
                Text(c.name).font(.system(size: 15, weight: .bold))
                Text(c.desc).font(.system(size: 12)).foregroundColor(GS.muted)
                Text(c.phone).font(.system(size: 14, weight: .bold)).foregroundColor(danger ? GS.danger : GS.primary)
            }
            Spacer()
            Button {
                if let u = URL(string: "tel://\(c.phone)") { openURL(u) }
            } label: {
                Label("Call", systemImage: "phone.fill")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(danger ? GS.danger : GS.primary)
                    .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
            }
            .buttonStyle(.plain)
        }
    }
}
