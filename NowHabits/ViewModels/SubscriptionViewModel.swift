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
        subscriptionInfo.subscriptionExpiresAt.map { $0 > Date() } ?? false
    }

    var hasTrialAccess: Bool {
        guard let trialExpiresAt = subscriptionInfo.trialExpiresAt else { return false }
        return subscriptionInfo.isTrialActive && trialExpiresAt > Date()
    }

    var requiresPayment: Bool {
        subscriptionInfo.trialStartedAt != nil && !hasTrialAccess && !isPremium
    }

    func startFreeTrial(on startDate: Date = Date()) async {
        let timeline = TrialTimeline(startDate: startDate)
        subscriptionInfo.currentTier = .free
        subscriptionInfo.isTrialActive = true
        subscriptionInfo.trialStartedAt = timeline.startDate
        subscriptionInfo.trialExpiresAt = timeline.endDate
        await TrialAccessManager.shared.startFreeTrial(on: startDate)
        hasCompletedOnboarding = true
        isShowingPaywall = false
    }

    func purchasePro() {
        subscriptionInfo.currentTier = .pro
        subscriptionInfo.isTrialActive = false
        subscriptionInfo.subscriptionExpiresAt = Calendar.current.date(byAdding: .month, value: 1, to: Date())
        subscriptionInfo.purchaseHistory.append(Purchase(id: UUID(), productID: "habitpet.pro", amount: 5.0, tier: .pro, date: Date()))
        hasCompletedOnboarding = true
        isShowingPaywall = false
    }

    func purchaseMax() {
        subscriptionInfo.currentTier = .max
        subscriptionInfo.isTrialActive = false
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
        Task {
            do {
                try await AppStore.sync()
            } catch {
                print("Failed to restore purchases: \(error)")
            }
        }
    }
}
