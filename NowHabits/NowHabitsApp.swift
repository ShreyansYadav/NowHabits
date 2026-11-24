import SwiftUI
import SwiftData

@main
struct NowHabitsApp: App {
    @AppStorage("app_theme_mode") private var selectedTheme: AppTheme = .system
    @AppStorage("isOnboardingCompleted") private var isOnboardingCompleted = false
    @Environment(\.scenePhase) private var scenePhase

    @State private var storeManager = StoreKitManager.shared
    @State private var trialManager = TrialAccessManager.shared
    @State private var authManager = AuthManager.shared
    @State private var themeManager = ThemeManager.shared

    var body: some Scene {
        WindowGroup {
            Group {
                if !isOnboardingCompleted {
                    OnboardingView(isOnboardingCompleted: $isOnboardingCompleted)
                } else if !authManager.isSignedIn {
                    SignInView()
                } else {
                    MainTabView()
                }
            }
            .tint(themeManager.activePrimaryAccent(for: storeManager.effectiveTier))
            .preferredColorScheme(selectedTheme.colorScheme)
            .task {
                await storeManager.refreshEntitlements()
                trialManager.refreshStoredTrialState()
                await authManager.checkExistingCredentialState()
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    Task {
                        await storeManager.refreshEntitlements()
                        trialManager.refreshStoredTrialState()
                    }
                }
            }
        }
        .modelContainer(for: Habit.self)
    }
}
