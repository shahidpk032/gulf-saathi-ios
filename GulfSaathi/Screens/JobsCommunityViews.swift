import SwiftUI

// MARK: - UAE Worker Jobs
struct JobsView: View {
    @EnvironmentObject var store: Store
    @Environment(\.openURL) var openURL
    @Binding var path: NavigationPath
    @State private var selectedCat = "All"
    @State private var jobs: [WorkerJob] = []
    @State private var loading = false
    @State private var errorMsg: String? = nil
    @State private var reportedId: String? = nil

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                HStack {
                    BigButton(title: "Post a Job (Free)", icon: "plus.circle.fill") {
                        path.append(Route.postjob)
                    }
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(GulfSaathiAPI.jobCategories, id: \.self) { cat in
                            ChipPill(label: cat, selected: selectedCat == cat) {
                                selectedCat = cat
                                Task { await loadJobs() }
                            }
                        }
                    }
                }

                NoteText(text: "Safety rule: Never pay any money or visa fee for a UAE job. Genuine UAE employers pay all visa costs.")

                if loading {
                    ProgressView("Loading UAE worker jobs...").padding(24)
                } else if let err = errorMsg, jobs.isEmpty {
                    GCard {
                        Text(err).foregroundColor(GS.danger)
                        OutlineButton(title: "Retry", icon: "arrow.clockwise") {
                            Task { await loadJobs() }
                        }
                    }
                } else if jobs.isEmpty {
                    GCard {
                        Text("No approved jobs in this category yet. Check back soon or tap All.")
                            .foregroundColor(GS.muted)
                    }
                } else {
                    ForEach(jobs) { job in
                        GCard {
                            HStack(alignment: .top) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(job.title)
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundColor(GS.ink)
                                    Text("\(job.company.isEmpty ? "UAE Employer" : job.company) • \(job.area)")
                                        .font(.system(size: 13, weight: .semibold))
                                        .foregroundColor(GS.primary)
                                }
                                Spacer()
                                Text(job.category)
                                    .font(.system(size: 11, weight: .bold))
                                    .foregroundColor(GS.blue)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(GS.blueLight)
                                    .clipShape(Capsule())
                            }
                            if !job.details.isEmpty {
                                Text(job.details)
                                    .font(.system(size: 14))
                                    .foregroundColor(GS.ink)
                            }
                            HStack(spacing: 8) {
                                if !job.whatsapp.isEmpty {
                                    Button {
                                        let digits = job.whatsapp.filter { $0.isNumber }
                                        if let u = URL(string: "https://wa.me/\(digits)") { openURL(u) }
                                    } label: {
                                        Label("WhatsApp", systemImage: "message.fill")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(GS.success)
                                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                                if !job.phone.isEmpty {
                                    Button {
                                        let digits = job.phone.filter { $0.isNumber || $0 == "+" }
                                        if let u = URL(string: "tel://\(digits)") { openURL(u) }
                                    } label: {
                                        Label("Call", systemImage: "phone.fill")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(.white)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(GS.primary)
                                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                                if !job.email.isEmpty {
                                    Button {
                                        if let u = URL(string: "mailto:\(job.email)") { openURL(u) }
                                    } label: {
                                        Label("Email", systemImage: "envelope.fill")
                                            .font(.system(size: 13, weight: .bold))
                                            .foregroundColor(GS.primary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 8)
                                            .background(GS.primaryLight)
                                            .clipShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
                                    }
                                    .buttonStyle(.plain)
                                }
                                Spacer()
                                Button {
                                    Task {
                                        _ = await GulfSaathiAPI.shared.reportJob(jobId: job.id, reason: "suspicious_or_fee")
                                        reportedId = job.id
                                    }
                                } label: {
                                    Text(reportedId == job.id ? "Reported" : "Report")
                                        .font(.system(size: 12, weight: .semibold))
                                        .foregroundColor(GS.danger)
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
        .navigationTitle("UAE Worker Jobs")
        .refreshable { await loadJobs() }
        .onAppear {
            if jobs.isEmpty { Task { await loadJobs() } }
        }
    }

    @MainActor
    private func loadJobs() async {
        loading = true
        let res = await GulfSaathiAPI.shared.fetchJobs(category: selectedCat)
        jobs = res.jobs
        errorMsg = res.error
        loading = false
    }
}

// MARK: - Post a Job (Pending Approval)
struct PostJobView: View {
    @EnvironmentObject var store: Store
    @State private var title = ""
    @State private var company = ""
    @State private var category = "Driver"
    @State private var area = "Al Quoz"
    @State private var details = ""
    @State private var whatsapp = ""
    @State private var email = ""
    @State private var phone = ""
    @State private var submitting = false
    @State private var statusMsg = ""
    @State private var isSuccess = false

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                GCard {
                    Text("Post a Free UAE Worker Job").font(.system(size: 16, weight: .bold))
                    NoteText(text: "Every job is reviewed before going live to protect workers from fake or fee-charging offers.")
                    LabeledField(label: "Job Title *", text: $title, placeholder: "e.g. Light Vehicle Driver")
                    LabeledField(label: "Company Name", text: $company, placeholder: "Company LLC")
                    Picker("Category", selection: $category) {
                        ForEach(GulfSaathiAPI.jobCategories.filter { $0 != "All" }, id: \.self) { c in
                            Text(c).tag(c)
                        }
                    }
                    .pickerStyle(.menu)
                    LabeledField(label: "UAE Area *", text: $area, placeholder: "Al Quoz / Deira / Musaffah")
                    LabeledField(label: "Details (Salary, visa, accommodation)", text: $details, placeholder: "Salary AED 2500 + visa + room")
                    LabeledField(label: "WhatsApp Number", text: $whatsapp, placeholder: "97150xxxxxxx", keyboard: .phonePad)
                    LabeledField(label: "Phone Number", text: $phone, placeholder: "+97150xxxxxxx", keyboard: .phonePad)
                    LabeledField(label: "Email", text: $email, placeholder: "hr@company.com", keyboard: .emailAddress)

                    if !statusMsg.isEmpty {
                        Text(statusMsg)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(isSuccess ? GS.success : GS.danger)
                    }

                    BigButton(
                        title: submitting ? "Submitting..." : "Submit for Approval",
                        icon: "paperplane.fill",
                        disabled: submitting || title.trimmingCharacters(in: .whitespaces).isEmpty
                    ) {
                        Task { await submit() }
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Post a Job")
    }

    @MainActor
    private func submit() async {
        submitting = true
        statusMsg = ""
        let res = await GulfSaathiAPI.shared.submitJob(
            title: title.trimmingCharacters(in: .whitespaces),
            company: company.trimmingCharacters(in: .whitespaces),
            category: category,
            area: area.trimmingCharacters(in: .whitespaces),
            details: details.trimmingCharacters(in: .whitespaces),
            whatsapp: whatsapp.trimmingCharacters(in: .whitespaces),
            email: email.trimmingCharacters(in: .whitespaces),
            phone: phone.trimmingCharacters(in: .whitespaces)
        )
        submitting = false
        switch res {
        case .success(let id):
            isSuccess = true
            statusMsg = "Submitted! Your job is pending approval (ID: \(id))."
            store.update { d in
                d.myPosts.insert(MyJobPost(id: id, title: title, area: area, status: "pending"), at: 0)
            }
            title = ""; details = ""
        case .failure(let err):
            isSuccess = false
            statusMsg = err.localizedDescription
        }
    }
}

// MARK: - Community Best Places
struct CommunityView: View {
    @EnvironmentObject var store: Store
    @State private var category = "Mess / Food"
    @State private var area = "Al Quoz"
    @State private var places: [CommunityPlace] = []
    @State private var newName = ""
    @State private var loading = false
    @State private var msg = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(GulfSaathiAPI.placeCategories, id: \.self) { c in
                            ChipPill(label: c, selected: category == c) {
                                category = c
                                Task { await load() }
                            }
                        }
                    }
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(GulfSaathiAPI.uaeAreas, id: \.self) { a in
                            ChipPill(label: a, selected: area == a) {
                                area = a
                                Task { await load() }
                            }
                        }
                    }
                }
                if loading {
                    ProgressView().padding(20)
                } else if places.isEmpty {
                    GCard { Text("No places voted yet in \(area) for \(category). Suggest one below!").foregroundColor(GS.muted) }
                } else {
                    ForEach(places) { p in
                        GCard {
                            HStack {
                                Text(p.name).font(.system(size: 15, weight: .bold))
                                Spacer()
                                Button {
                                    Task {
                                        let ok = await GulfSaathiAPI.shared.votePlace(placeId: p.id, voterId: store.data.settings.voterId)
                                        if ok { await load() }
                                    }
                                } label: {
                                    Label("\(p.votes)", systemImage: "hand.thumbsup.fill")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 6)
                                        .background(GS.primary)
                                        .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                GCard {
                    Text("Suggest a Good Place").font(.system(size: 15, weight: .bold))
                    LabeledField(label: "Place Name", text: $newName, placeholder: "e.g. Kerala Mess Al Quoz")
                    if !msg.isEmpty { Text(msg).font(.system(size: 13)).foregroundColor(GS.success) }
                    BigButton(title: "Submit Suggestion", icon: "plus.circle.fill", disabled: newName.trimmingCharacters(in: .whitespaces).isEmpty) {
                        Task {
                            let ok = await GulfSaathiAPI.shared.suggestPlace(name: newName, category: category, area: area)
                            msg = ok ? "Submitted for approval!" : "Could not submit right now."
                            if ok { newName = "" }
                        }
                    }
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Community Best Places")
        .onAppear { Task { await load() } }
    }

    @MainActor
    private func load() async {
        loading = true
        places = await GulfSaathiAPI.shared.fetchPlaces(category: category, area: area)
        loading = false
    }
}
