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
        subscriptionInfo.currentTier = .natural
        subscriptionInfo.isTrialActive = true
        subscriptionInfo.trialStartedAt = timeline.startDate
        subscriptionInfo.trialExpiresAt = timeline.endDate
        await TrialAccessManager.shared.startFreeTrial(on: startDate)
        hasCompletedOnboarding = true
        isShowingPaywall = false
    }

    func purchasePro() {
        subscriptionInfo.currentTier = .executive
        subscriptionInfo.isTrialActive = false
        subscriptionInfo.subscriptionExpiresAt = Calendar.current.date(byAdding: .month, value: 1, to: Date())
        subscriptionInfo.purchaseHistory.append(Purchase(id: UUID(), productID: "habitpet.pro", amount: 5.0, tier: .executive, date: Date()))
        hasCompletedOnboarding = true
        isShowingPaywall = false
    }

    func purchaseMax() {
        subscriptionInfo.currentTier = .ultra
        subscriptionInfo.isTrialActive = false
        subscriptionInfo.subscriptionExpiresAt = Calendar.current.date(byAdding: .month, value: 1, to: Date())
        subscriptionInfo.purchaseHistory.append(Purchase(id: UUID(), productID: "habitpet.max", amount: 5.0, tier: .ultra, date: Date()))
        hasCompletedOnboarding = true
        isShowingPaywall = false
    }

    func canAddMoreHabits(_ currentHabitCount: Int) -> Bool {
        let limit = subscriptionInfo.currentTier?.maxHabits ?? SubscriptionTier.natural.maxHabits
        return currentHabitCount < limit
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
