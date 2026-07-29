import Foundation
import StoreKit
import SwiftUI
import Combine

@MainActor
final class SubscriptionViewModel: ObservableObject {
    @Published var subscriptionInfo: SubscriptionInfo = .init()
    @Published var isShowingPaywall = false
    @Published var hasCompletedOnboarding = false

    var isPremium: Bool {
        subscriptionInfo.currentTier != .free
    }

    func startFreeTrial() {
        subscriptionInfo.currentTier = .pro
        subscriptionInfo.isTrialActive = true
        subscriptionInfo.trialExpiresAt = Calendar.current.date(byAdding: .day, value: 7, to: Date())
        hasCompletedOnboarding = true
        isShowingPaywall = false
    }

    func purchasePro() {
        subscriptionInfo.currentTier = .pro
        subscriptionInfo.subscriptionExpiresAt = Calendar.current.date(byAdding: .month, value: 1, to: Date())
        subscriptionInfo.purchaseHistory.append(Purchase(id: UUID(), productID: "habitpet.pro", amount: 2.0, tier: .pro, date: Date()))
        hasCompletedOnboarding = true
        isShowingPaywall = false
    }

    func purchaseMax() {
        subscriptionInfo.currentTier = .max
        subscriptionInfo.subscriptionExpiresAt = Calendar.current.date(byAdding: .month, value: 1, to: Date())
        subscriptionInfo.purchaseHistory.append(Purchase(id: UUID(), productID: "habitpet.max", amount: 5.0, tier: .max, date: Date()))
        hasCompletedOnboarding = true
        isShowingPaywall = false
    }

    func canAddMoreHabits(_ currentHabitCount: Int) -> Bool {
        currentHabitCount < subscriptionInfo.currentTier.maxHabits
    }
    
    // MARK: - Restore Purchases
    func restorePurchases() {
        // If using StoreKit 2:
        Task {
            do {
                try await AppStore.sync()
                // Update your premium status here if needed
            } catch {
                print("Failed to restore purchases: \(error)")
            }
        }
        
    }
}
