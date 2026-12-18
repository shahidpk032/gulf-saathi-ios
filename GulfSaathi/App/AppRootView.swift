import SwiftUI

enum Route: Hashable {
    case lang
    case settings
    case work
    case rules
    case salary
    case gratuity
    case rates
    case sendhome
    case money
    case loans
    case jobs
    case postjob
    case community
    case recharge
    case flights
    case split
    case rights
    case checks
    case visa
    case freehelp
    case help
    case health
    case locker
    case cv
    case driving
    case invite
}

struct AppRootView: View {
    @EnvironmentObject var store: Store
    @State private var path = NavigationPath()

    var body: some View {
        VStack(spacing: 0) {
            if store.data.settings.lang.isEmpty {
                LanguagePickerView(isFirstLaunch: true)
            } else {
                NavigationStack(path: $path) {
                    HomeView(path: $path)
                        .navigationDestination(for: Route.self) { route in
                            destinationView(route)
                        }
                }
                .tint(GS.primary)
            }
            // Owner rule: ONE small adaptive bottom AdMob banner on EVERY screen. Never full-screen ads.
            AdBannerSlot()
        }
        .background(GS.bg.ignoresSafeArea())
    }

    @ViewBuilder
    private func destinationView(_ route: Route) -> some View {
        switch route {
        case .lang: LanguagePickerView(isFirstLaunch: false)
        case .settings: SettingsView()
        case .work: WorkLogView(path: $path)
        case .rules: CompanyOTRulesView()
        case .salary: SalaryCheckView()
        case .gratuity: GratuityView()
        case .rates: RatesView()
        case .sendhome: SendHomeView()
        case .money: MoneyView()
        case .loans: LoansView()
        case .jobs: JobsView(path: $path)
        case .postjob: PostJobView()
        case .community: CommunityView()
        case .recharge: RechargeView()
        case .flights: FlightsView()
        case .split: SplitExpensesView()
        case .rights: RightsView()
        case .checks: OfficialChecksView()
        case .visa: VisaOverstayView()
        case .freehelp: FreeHelpView()
        case .help: EmergencyHelpView()
        case .health: HealthFinderView()
        case .locker: LockerView()
        case .cv: CvMakerView()
        case .driving: DrivingView()
        case .invite: InviteShareView()
        }
    }
}
