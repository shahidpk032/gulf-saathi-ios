import SwiftUI
import LocalAuthentication
import UIKit

// MARK: - On-Device Document Locker (No server upload, no cloud backup)
struct LockerView: View {
    @EnvironmentObject var store: Store
    @State private var unlocked = false
    @State private var docType = "Passport"
    @State private var docNum = ""
    @State private var expiry = Calendar.current.date(byAdding: .year, value: 1, to: Date()) ?? Date()
    private let types = ["Passport", "Emirates ID", "UAE Visa", "Driving License", "Labour Card", "Insurance Card"]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                GCard(bg: GS.purpleLight, border: GS.purple.opacity(0.35)) {
                    Label("Private On-Device Locker", systemImage: "lock.shield.fill")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(GS.purple)
                    NoteText(text: "Saved ONLY on your iPhone with iOS file protection. Never uploaded to any server or cloud backup.")
                }

                if !unlocked {
                    BigButton(title: "Unlock with Face ID / Passcode", icon: "faceid") {
                        authenticate()
                    }
                } else {
                    GCard {
                        Text("Add Document & Expiry Reminder").font(.system(size: 16, weight: .bold))
                        Picker("Document Type", selection: $docType) {
                            ForEach(types, id: \.self) { t in Text(t).tag(t) }
                        }
                        .pickerStyle(.menu)
                        LabeledField(label: "Document Number (optional)", text: $docNum, placeholder: "784-xxxx-xxxxxxx-x")
                        DatePicker("Expiry Date", selection: $expiry, displayedComponents: .date)
                        BigButton(title: "Save to Locker", icon: "checkmark.shield.fill") {
                            store.update { d in
                                d.docs.insert(LockerDoc(type: docType, number: docNum, expiry: Formatters.formatDate(expiry)), at: 0)
                            }
                            docNum = ""
                        }
                    }

                    ForEach(store.data.docs) { doc in
                        GCard {
                            HStack {
                                VStack(alignment: .leading, spacing: 3) {
                                    Text(doc.type).font(.system(size: 15, weight: .bold))
                                    if !doc.number.isEmpty {
                                        Text("No: \(doc.number)").font(.system(size: 13)).foregroundColor(GS.ink)
                                    }
                                    Text("Expires: \(doc.expiry)").font(.system(size: 12, weight: .semibold)).foregroundColor(GS.warning)
                                }
                                Spacer()
                                Button {
                                    store.update { d in d.docs.removeAll { $0.id == doc.id } }
                                } label: {
                                    Image(systemName: "trash").foregroundColor(GS.danger)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Document Locker")
    }

    private func authenticate() {
        let ctx = LAContext()
        var err: NSError?
        if ctx.canEvaluatePolicy(.deviceOwnerAuthentication, error: &err) {
            ctx.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Unlock your private Document Locker") { ok, _ in
                DispatchQueue.main.async { unlocked = ok }
            }
        } else {
            unlocked = true
        }
    }
}

// MARK: - Simple CV Maker (Exports English PDF)
struct CvMakerView: View {
    @EnvironmentObject var store: Store
    @State private var name = ""
    @State private var job = ""
    @State private var years = "3"
    @State private var phone = ""
    @State private var skills = ""
    @State private var languages = "English, Hindi"
    @State private var pdfURL: URL? = nil
    @State private var showShare = false

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                GCard {
                    Text("Simple UAE Worker CV (English PDF)").font(.system(size: 16, weight: .bold))
                    LabeledField(label: "Full Name", text: $name, placeholder: "Your Full Name")
                    LabeledField(label: "Job Role", text: $job, placeholder: "e.g. Electrician / Driver / Mason")
                    LabeledField(label: "Years of Experience", text: $years, placeholder: "3", keyboard: .numberPad)
                    LabeledField(label: "UAE Mobile / WhatsApp", text: $phone, placeholder: "+971 50 xxx xxxx", keyboard: .phonePad)
                    LabeledField(label: "Skills (comma separated)", text: $skills, placeholder: "Wiring, Safety, Maintenance")
                    LabeledField(label: "Languages", text: $languages, placeholder: "English, Hindi, Malayalam")

                    BigButton(title: "Generate & Share PDF CV", icon: "doc.richtext.fill", disabled: name.trimmingCharacters(in: .whitespaces).isEmpty) {
                        saveProfile()
                        pdfURL = renderCvPDF()
                        if pdfURL != nil { showShare = true }
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("CV Maker")
        .sheet(isPresented: $showShare) {
            if let u = pdfURL { ShareSheet(items: [u]) }
        }
        .onAppear {
            let cv = store.data.cv
            name = cv.name; job = cv.job; years = String(cv.years); phone = cv.phone
            skills = cv.skills.joined(separator: ", ")
            languages = cv.languages.joined(separator: ", ")
        }
    }

    private func saveProfile() {
        store.update { d in
            d.cv = CvProfile(
                name: name, job: job, years: Int(years) ?? 1, countries: ["UAE"],
                skills: skills.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) },
                languages: languages.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) },
                phone: phone
            )
        }
    }

    private func renderCvPDF() -> URL? {
        let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842)
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        let data = renderer.pdfData { ctx in
            ctx.beginPage()
            let titleAttr: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 26), .foregroundColor: UIColor(red: 0, green: 0.41, blue: 0.36, alpha: 1)]
            let subAttr: [NSAttributedString.Key: Any] = [.font: UIFont.boldSystemFont(ofSize: 16), .foregroundColor: UIColor.darkGray]
            let bodyAttr: [NSAttributedString.Key: Any] = [.font: UIFont.systemFont(ofSize: 14), .foregroundColor: UIColor.black]

            (name as NSString).draw(at: CGPoint(x: 44, y: 50), withAttributes: titleAttr)
            ("\(job)  •  \(years) Years Experience (UAE)" as NSString).draw(at: CGPoint(x: 44, y: 88), withAttributes: subAttr)
            ("Phone / WhatsApp: \(phone)" as NSString).draw(at: CGPoint(x: 44, y: 120), withAttributes: bodyAttr)
            ("Skills: \(skills)" as NSString).draw(in: CGRect(x: 44, y: 160, width: 500, height: 120), withAttributes: bodyAttr)
            ("Languages: \(languages)" as NSString).draw(in: CGRect(x: 44, y: 280, width: 500, height: 80), withAttributes: bodyAttr)
            ("Prepared with Gulf Saathi — Free UAE Worker Helper" as NSString).draw(at: CGPoint(x: 44, y: 790), withAttributes: [.font: UIFont.systemFont(ofSize: 11), .foregroundColor: UIColor.gray])
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("GulfSaathi_CV.pdf")
        try? data.write(to: url)
        return url
    }
}

// MARK: - UAE Driving Theory Practice & License Steps
struct DrivingView: View {
    @State private var idx = 0
    @State private var selected: Int? = nil
    @State private var score = 0

    var body: some View {
        let q = DrivingData.questions[idx]
        ScrollView {
            VStack(spacing: 12) {
                GCard {
                    Text("RTA Theory Practice (\(idx + 1)/\(DrivingData.questions.count))  •  Score: \(score)")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundColor(GS.primary)
                    Text(q.question).font(.system(size: 16, weight: .bold))
                    ForEach(Array(q.options.enumerated()), id: \.offset) { i, opt in
                        let isPicked = selected == i
                        let isCorrect = i == q.answerIndex
                        Button {
                            if selected == nil {
                                selected = i
                                if isCorrect { score += 1 }
                            }
                        } label: {
                            HStack {
                                Text(opt).font(.system(size: 14, weight: .semibold)).foregroundColor(GS.ink)
                                Spacer()
                                if selected != nil && isCorrect {
                                    Image(systemName: "checkmark.circle.fill").foregroundColor(GS.success)
                                } else if isPicked && !isCorrect {
                                    Image(systemName: "xmark.circle.fill").foregroundColor(GS.danger)
                                }
                            }
                            .padding(11)
                            .background(selected == nil ? GS.bg : (isCorrect ? GS.successLight : (isPicked ? GS.dangerLight : GS.bg)))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(.plain)
                    }
                    if selected != nil {
                        BigButton(title: idx + 1 < DrivingData.questions.count ? "Next Question" : "Restart Quiz", icon: "arrow.right") {
                            if idx + 1 < DrivingData.questions.count {
                                idx += 1
                            } else {
                                idx = 0; score = 0
                            }
                            selected = nil
                        }
                    }
                }

                SectionLabel(text: "UAE Driving License Steps")
                ForEach(DrivingData.steps, id: \.0) { title, desc in
                    GCard {
                        Text(title).font(.system(size: 15, weight: .bold))
                        Text(desc).font(.system(size: 13)).foregroundColor(GS.muted)
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("UAE Driving Test")
    }
}

// MARK: - Invite & Share Friends
struct InviteShareView: View {
    @State private var showShare = false
    private let msg = "Try Gulf Saathi — 100% free app for UAE workers! Live AED & Dubai gold rates, overtime & gratuity calculator, UAE worker jobs, du/e&/Virgin data packs, labour rights & split expenses."

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                GCard(bg: GS.primaryLight, border: GS.primary) {
                    Text("Help Your Roommates & Friends Save Money")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(GS.primary)
                    Text(msg).font(.system(size: 14)).foregroundColor(GS.ink)
                    BigButton(title: "Share via WhatsApp / Messages", icon: "square.and.arrow.up") {
                        showShare = true
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Invite Friends")
        .sheet(isPresented: $showShare) {
            ShareSheet(items: [msg])
        }
    }
}

// MARK: - Settings & Local Backup
struct SettingsView: View {
    @EnvironmentObject var store: Store
    @State private var showBackupShare = false

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                GCard {
                    Text("Gulf Saathi iOS v1.0.9").font(.system(size: 16, weight: .bold))
                    NoteText(text: "100% free for UAE workers. No premium tier, no full-screen ads.")
                    Toggle("Daily Gold & FX Rate Updates", isOn: Binding(
                        get: { store.data.settings.dailyRates },
                        set: { v in store.update { $0.settings.dailyRates = v } }
                    ))
                    OutlineButton(title: "Export Local Data Backup (JSON)", icon: "square.and.arrow.up") {
                        showBackupShare = true
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Settings")
        .sheet(isPresented: $showBackupShare) {
            ShareSheet(items: [store.exportJSONString()])
        }
    }
}
