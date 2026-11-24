//
//  SubscriptionViewModel.swift
//  NowHabits
//

import Foundation
import StoreKit
import SwiftUI
import Observation

@Observable
@MainActor
final class SubscriptionViewModel {
    var isShowingPaywall = false
    var hasCompletedOnboarding = false

    private var storeManager = StoreKitManager.shared
    private var trialManager = TrialAccessManager.shared

    var isPremium: Bool {
        storeManager.isPremium
    }

    var hasTrialAccess: Bool {
        trialManager.isTrialActive
    }

    var currentTier: SubscriptionTier {
        storeManager.effectiveTier
    }

    func startFreeTrial(on startDate: Date = Date()) async {
        await trialManager.startFreeTrial(on: startDate)
        hasCompletedOnboarding = true
        isShowingPaywall = false
    }

    func purchasePro(period: BillingPeriod) async {
        let success = await storeManager.purchase(tier: .pro, period: period)
        if success {
            hasCompletedOnboarding = true
            isShowingPaywall = false
        }
    }

    func purchaseExclusive(period: BillingPeriod) async {
        let success = await storeManager.purchase(tier: .exclusive, period: period)
        if success {
            hasCompletedOnboarding = true
            isShowingPaywall = false
        }
    }

    func canAddMoreHabits(_ currentHabitCount: Int) -> Bool {
        let limit = currentTier.maxHabits
        return currentHabitCount < limit
    }
    
    func restorePurchases() {
        Task {
            await storeManager.restorePurchases()
        }
    }
}

