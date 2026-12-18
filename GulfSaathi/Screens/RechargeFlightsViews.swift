import SwiftUI

// MARK: - Recharge & Data (du, e&, Virgin — cheapest per GB first, tourist plans hidden)
struct RechargeView: View {
    @Environment(\.openURL) var openURL
    @State private var selectedNet: String? = nil

    var body: some View {
        let packs = RechargePacks.sorted(RechargePacks.bundled, network: selectedNet)

        ScrollView {
            VStack(spacing: 12) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ChipPill(label: "All", selected: selectedNet == nil) { selectedNet = nil }
                        ForEach(RechargePacks.networks, id: \.self) { net in
                            ChipPill(label: net, selected: selectedNet == net) { selectedNet = net }
                        }
                    }
                }

                NoteText(text: "Sorted cheapest AED per GB first (5% VAT included). Tourist/visitor plans are hidden. Checked \(RechargePacks.checkedDate).")

                ForEach(packs) { p in
                    GCard {
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack(spacing: 6) {
                                    Text(p.network)
                                        .font(.system(size: 11, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 3)
                                        .background(netColor(p.network))
                                        .clipShape(Capsule())
                                    Text(p.name)
                                        .font(.system(size: 15, weight: .bold))
                                        .foregroundColor(GS.ink)
                                }
                                HStack(spacing: 10) {
                                    if let gb = p.gb {
                                        Text("\(Formatters.num(gb, gb < 1 ? 2 : 1)) GB")
                                            .font(.system(size: 14, weight: .bold))
                                            .foregroundColor(GS.primary)
                                    }
                                    Text(p.days > 0 ? "\(p.days) days" : "Until renewal")
                                        .font(.system(size: 13))
                                        .foregroundColor(GS.muted)
                                    if let ppg = p.aedPerGb {
                                        Text("AED \(Formatters.num(ppg, 1))/GB")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(GS.success)
                                    }
                                }
                                if !p.minutes.isEmpty || p.socialGb > 0 || !p.note.isEmpty {
                                    let extras = [
                                        p.minutes.isEmpty ? nil : p.minutes,
                                        p.socialGb > 0 ? "+\(Formatters.num(p.socialGb, 1)) GB social" : nil,
                                        p.note.isEmpty ? nil : p.note,
                                    ].compactMap { $0 }.joined(separator: " • ")
                                    Text(extras)
                                        .font(.system(size: 12))
                                        .foregroundColor(GS.muted)
                                }
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 6) {
                                Text("AED \(Formatters.num(p.aed, p.aed.truncatingRemainder(dividingBy: 1) == 0 ? 0 : 2))")
                                    .font(.system(size: 16, weight: .bold))
                                    .foregroundColor(GS.ink)
                                if let u = URL(string: p.url) {
                                    Button { openURL(u) } label: {
                                        Text("Open")
                                            .font(.system(size: 12, weight: .bold))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 10)
                                            .padding(.vertical, 6)
                                            .background(GS.primary)
                                            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Recharge & Data")
    }

    private func netColor(_ n: String) -> Color {
        switch n {
        case "du": return GS.blue
        case "e&": return GS.danger
        default: return GS.purple
        }
    }
}

// MARK: - Flights (UAE -> Home Cities via Aviasales)
struct FlightsView: View {
    @Environment(\.openURL) var openURL
    @State private var origin = "DXB"
    @State private var dest = "COK"

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                GCard(bg: GS.blueLight, border: GS.blue.opacity(0.3)) {
                    Text("Compare Cheap Flights Home")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundColor(GS.ink)
                    Text("Check cheapest one-way fares from Dubai (DXB), Sharjah (SHJ) and Abu Dhabi (AUH) to your home city.")
                        .font(.system(size: 13))
                        .foregroundColor(GS.muted)
                }

                GCard {
                    SectionLabel(text: "From (UAE Airport)")
                    HStack(spacing: 8) {
                        ForEach(FlightCities.uaeOrigins) { o in
                            ChipPill(label: "\(o.code) (\(o.city))", selected: origin == o.code) {
                                origin = o.code
                            }
                        }
                    }

                    SectionLabel(text: "To (Home City)")
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(FlightCities.homeDestinations) { d in
                            Button { dest = d.code } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(d.city).font(.system(size: 13, weight: .bold)).foregroundColor(dest == d.code ? .white : GS.ink)
                                        Text("\(d.code) • \(d.country)").font(.system(size: 11)).foregroundColor(dest == d.code ? .white.opacity(0.85) : GS.muted)
                                    }
                                    Spacer()
                                }
                                .padding(10)
                                .background(dest == d.code ? GS.primary : GS.bg)
                                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    BigButton(title: "Search \(origin) → \(dest) Fares", icon: "airplane.departure") {
                        let urlStr = "https://www.aviasales.com/search/\(origin)01\(dest)1?marker=818436"
                        if let u = URL(string: urlStr) { openURL(u) }
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Flights Home")
    }
}
