//
//  NowHabitsApp.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 07/07/26.
//

import SwiftUI
import SwiftData

@main
struct NowHabitsApp: App {
    @AppStorage("isDarkMode") private var isDarkMode = false
    @StateObject private var petVM = PetViewModel()
    @StateObject private var subscriptionVM = SubscriptionViewModel()

    var body: some Scene {
        WindowGroup {
            Group {
                if subscriptionVM.hasCompletedOnboarding {
                    MainTabView(petVM: petVM, subscriptionVM: subscriptionVM)
                } else {
                    OnboardingView(subscriptionVM: subscriptionVM)
                }
            }
        }
        .modelContainer(for: Habit.self)
    }
}
