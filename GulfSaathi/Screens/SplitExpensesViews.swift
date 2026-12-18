import SwiftUI

// MARK: - Split Expenses (Email-Code Sign-In + Local/Roommate Expense Splitting)
struct SplitExpensesView: View {
    @EnvironmentObject var store: Store
    @State private var email = ""
    @State private var code = ""
    @State private var userName = ""
    @State private var codeSent = false
    @State private var authMsg = ""
    @State private var authBusy = false

    @State private var newGroupName = ""
    @State private var newMembers = "Me, Friend 1, Friend 2"
    @State private var selectedGroupId: String? = nil

    @State private var expDescr = ""
    @State private var expAmount = ""
    @State private var expPaidBy = ""
    @State private var showShareInvite = false
    @State private var inviteText = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                accountCard
                createGroupCard
                ForEach(store.data.splitGroups) { group in
                    groupCard(group)
                }
            }
            .padding(14)
        }
        .background(GS.bg)
        .navigationTitle("Split Expenses")
        .sheet(isPresented: $showShareInvite) {
            ShareSheet(items: [inviteText])
        }
    }

    private var accountCard: some View {
        GCard(bg: GS.purpleLight.opacity(0.6), border: GS.purple.opacity(0.3)) {
            if store.data.splitSession.isSignedIn {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Signed in: \(store.data.splitSession.name.isEmpty ? store.data.splitSession.email : store.data.splitSession.name)")
                            .font(.system(size: 14, weight: .bold))
                        Text(store.data.splitSession.email)
                            .font(.system(size: 12)).foregroundColor(GS.muted)
                    }
                    Spacer()
                    Button("Sign Out") {
                        let tok = store.data.splitSession.token
                        Task { await GulfSaathiAPI.shared.signOut(token: tok) }
                        store.update { $0.splitSession = SplitSession() }
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(GS.danger)
                }
            } else {
                Text("Email-Code Sign-In (Optional)")
                    .font(.system(size: 15, weight: .bold))
                NoteText(text: "Sign in with a 6-digit email code to sync groups, or use Split Expenses right away below without signing in.")
                LabeledField(label: "Email Address", text: $email, placeholder: "you@email.com", keyboard: .emailAddress)
                if codeSent {
                    LabeledField(label: "6-Digit Code", text: $code, placeholder: "123456", keyboard: .numberPad)
                    LabeledField(label: "Your Name", text: $userName, placeholder: "Your name")
                }
                if !authMsg.isEmpty {
                    Text(authMsg).font(.system(size: 13, weight: .semibold)).foregroundColor(GS.primary)
                }
                if !codeSent {
                    BigButton(title: authBusy ? "Sending..." : "Send Email Code", icon: "envelope.badge.fill", disabled: authBusy || !email.contains("@")) {
                        Task { await sendCode() }
                    }
                } else {
                    BigButton(title: authBusy ? "Verifying..." : "Verify & Sign In", icon: "checkmark.seal.fill", disabled: authBusy || code.count < 4) {
                        Task { await verifyCode() }
                    }
                }
            }
        }
    }

    private var createGroupCard: some View {
        GCard {
            Text("New Room / Mess Split Group").font(.system(size: 16, weight: .bold))
            LabeledField(label: "Group Name", text: $newGroupName, placeholder: "e.g. Room 204 Mess")
            LabeledField(label: "Members (comma separated)", text: $newMembers, placeholder: "Me, Ravi, Bilal")
            BigButton(title: "Create Group", icon: "person.3.fill", disabled: newGroupName.trimmingCharacters(in: .whitespaces).isEmpty) {
                let members = newMembers.split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
                let g = LocalSplitGroup(name: newGroupName.trimmingCharacters(in: .whitespaces), members: members.isEmpty ? ["Me"] : members)
                store.update { $0.splitGroups.insert(g, at: 0) }
                newGroupName = ""
                selectedGroupId = g.id
            }
        }
    }

    private func groupCard(_ group: LocalSplitGroup) -> some View {
        let total = group.expenses.reduce(0) { $0 + $1.amountAed }
        let balances = computeBalances(group)
        return GCard {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(group.name).font(.system(size: 17, weight: .bold))
                    Text("\(group.members.joined(separator: ", ")) • Total: \(Formatters.aed(total))")
                        .font(.system(size: 12)).foregroundColor(GS.muted)
                }
                Spacer()
                Button {
                    inviteText = "Join our Gulf Saathi Split Expenses group '\(group.name)' (Code: \(group.inviteCode)). Total so far: \(Formatters.aed(total))."
                    showShareInvite = true
                } label: {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundColor(GS.primary)
                        .padding(8)
                        .background(GS.primaryLight)
                        .clipShape(Circle())
                }
                .buttonStyle(.plain)
            }

            // Net balances
            if !balances.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    ForEach(balances.sorted(by: { $0.key < $1.key }), id: \.key) { member, bal in
                        HStack {
                            Text(member).font(.system(size: 13, weight: .semibold))
                            Spacer()
                            Text(bal >= 0 ? "Gets \(Formatters.aed(bal))" : "Owes \(Formatters.aed(-bal))")
                                .font(.system(size: 13, weight: .bold))
                                .foregroundColor(bal >= 0 ? GS.success : GS.danger)
                        }
                    }
                }
                .padding(8)
                .background(GS.bg)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            if selectedGroupId == group.id {
                Divider()
                LabeledField(label: "Expense Description", text: $expDescr, placeholder: "Groceries / DEWA / Wi-Fi")
                LabeledField(label: "Amount (AED)", text: $expAmount, placeholder: "120", keyboard: .decimalPad)
                Picker("Paid By", selection: $expPaidBy) {
                    ForEach(group.members, id: \.self) { m in Text(m).tag(m) }
                }
                .pickerStyle(.segmented)
                BigButton(title: "Add Equal Split", icon: "plus.circle.fill") {
                    if let amt = Double(expAmount), amt > 0, !expDescr.trimmingCharacters(in: .whitespaces).isEmpty {
                        let payer = expPaidBy.isEmpty ? (group.members.first ?? "Me") : expPaidBy
                        let exp = LocalSplitExpense(descr: expDescr, amountAed: amt, paidBy: payer, splitAmong: group.members)
                        store.update { d in
                            if let idx = d.splitGroups.firstIndex(where: { $0.id == group.id }) {
                                d.splitGroups[idx].expenses.insert(exp, at: 0)
                            }
                        }
                        expDescr = ""; expAmount = ""
                    }
                }
            } else {
                OutlineButton(title: "Add Expense", icon: "plus") {
                    selectedGroupId = group.id
                    expPaidBy = group.members.first ?? "Me"
                }
            }
        }
    }

    private func computeBalances(_ group: LocalSplitGroup) -> [String: Double] {
        var bal: [String: Double] = Dictionary(uniqueKeysWithValues: group.members.map { ($0, 0.0) })
        for e in group.expenses {
            let count = Double(max(1, e.splitAmong.count))
            let share = e.amountAed / count
            bal[e.paidBy, default: 0] += e.amountAed
            for m in e.splitAmong {
                bal[m, default: 0] -= share
            }
        }
        return bal
    }

    @MainActor
    private func sendCode() async {
        authBusy = true; authMsg = ""
        let r = await GulfSaathiAPI.shared.requestEmailCode(email: email.trimmingCharacters(in: .whitespaces))
        authBusy = false
        switch r {
        case .success:
            codeSent = true
            authMsg = "6-digit code sent to \(email). Check your inbox."
        case .failure(let e):
            authMsg = e.localizedDescription
        }
    }

    @MainActor
    private func verifyCode() async {
        authBusy = true; authMsg = ""
        let r = await GulfSaathiAPI.shared.verifyEmailCode(
            email: email.trimmingCharacters(in: .whitespaces),
            code: code.trimmingCharacters(in: .whitespaces),
            name: userName.trimmingCharacters(in: .whitespaces)
        )
        authBusy = false
        switch r {
        case .success(let session):
            store.update { $0.splitSession = session }
            codeSent = false; code = ""; authMsg = ""
        case .failure(let e):
            authMsg = e.localizedDescription
        }
    }
}
