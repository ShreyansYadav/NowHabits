//
//  NowHabitsApp.swift
//  NowHabits
//

import SwiftUI
import SwiftData

@main
struct NowHabitsApp: App {
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("isOnboardingCompleted") private var isOnboardingCompleted = false
    @Environment(\.scenePhase) private var scenePhase
    @State private var storeManager = StoreKitManager.shared
    @State private var trialManager = TrialAccessManager.shared
    @State private var authManager = AuthManager.shared

    var body: some Scene {
        WindowGroup {
            Group {
                if !isOnboardingCompleted {
                    // STEP 1: Onboarding + trial paywall shown first
                    OnboardingPaywallView(isOnboardingCompleted: $isOnboardingCompleted)
                } else if !authManager.isSignedIn {
                    // STEP 2: Sign in shown last, after onboarding is done
                    SignInView()
                } else if trialManager.hasAccess(isPremium: storeManager.isPremium) {
                    MainTabView()
                } else {
                    PaywallView(storeKit: storeManager)
                }
            }
            .preferredColorScheme(isDarkMode ? .dark : .light)
            .task {
                await storeManager.refreshEntitlements()
                trialManager.refreshStoredTrialState()
                await authManager.checkExistingCredentialState()
            }
            .onChange(of: scenePhase) { newPhase in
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
