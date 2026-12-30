import SwiftUI
import SwiftData

@main
struct NowHabitsApp: App {

    @AppStorage("app_theme_mode")
    private var selectedTheme: AppTheme = .system

    @AppStorage("isOnboardingCompleted")
    private var isOnboardingCompleted = false

    @Environment(\.scenePhase)
    private var scenePhase

    @State private var storeManager = StoreKitManager.shared
    @State private var trialManager = TrialAccessManager.shared
    @State private var authManager = AuthManager.shared
    @State private var themeManager = ThemeManager.shared

    @State private var showSplash = true

    var body: some Scene {
        WindowGroup {
            ZStack {

                // Your existing app
                Group {
                    if !isOnboardingCompleted {
                        OnboardingView(
                            isOnboardingCompleted: $isOnboardingCompleted
                        )
                    } else {
                        MainTabView()
                    }
                }

                // Splash screen overlay
                if showSplash {
                    NowHabitsSplashView()
                        .transition(.opacity)
                        .zIndex(1)
                }
            }
            .tint(
                themeManager.activePrimaryAccent(
                    for: storeManager.effectiveTier
                )
            )
            .preferredColorScheme(selectedTheme.colorScheme)

            // Existing initialization
            .task {
                await storeManager.refreshEntitlements()
                trialManager.refreshStoredTrialState()
                await authManager.checkExistingCredentialState()
            }

            // Splash timing
            .task {
                try? await Task.sleep(for: .seconds(2))

                withAnimation(.easeOut(duration: 0.6)) {
                    showSplash = false
                }
            }

            // Existing scene phase behavior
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

// MARK: - Splash Screen

// MARK: - Splash Screen

struct NowHabitsSplashView: View {

    private let backgroundColor = Color(
        red: 250 / 255,
        green: 244 / 255,
        blue: 225 / 255
    )

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Matching cream background
                backgroundColor
                    .ignoresSafeArea()

                // Preserve the original image proportions
                Image("NowHabitsSplash")
                    .resizable()
                    .scaledToFit()
                    .frame(
                        maxWidth: min(geometry.size.width, 500),
                        maxHeight: geometry.size.height
                    )
                    .frame(
                        width: geometry.size.width,
                        height: geometry.size.height,
                        alignment: .center
                    )
            }
        }
        .ignoresSafeArea()
    }
}

