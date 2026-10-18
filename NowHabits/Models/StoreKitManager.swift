//  StoreKitManager.swift
//  NowHabits

import Foundation
import StoreKit
import Observation

@Observable
final class StoreKitManager {
    static let shared = StoreKitManager()

    static let basicProductID = "com.shreyansyadav.nowhabits.app.basic.monthly"
    static let goldProductID = "com.shreyansyadav.nowhabits.app.gold.monthly"
    static let plusProductID = "com.shreyansyadav.nowhabits.app.plus.monthly"

    private(set) var products: [Product] = []
    private(set) var purchasedProductIDs: Set<String> = []
    private var updateListenerTask: Task<Void, Error>?

    var isPremium: Bool { !purchasedProductIDs.isEmpty }

    var currentTier: SubscriptionTier? {
        SubscriptionTier.allCases.first { purchasedProductIDs.contains($0.productID) }
    }

    private init() {
        updateListenerTask = listenForTransactions()
        Task {
            await fetchProducts()
            await updateSubscriptionStatus()
        }
    }

    deinit {
        updateListenerTask?.cancel()
    }

    func fetchProducts() async {
        do {
            products = try await Product.products(for: [
                Self.basicProductID, Self.goldProductID, Self.plusProductID
            ])
        } catch {
            print("Failed to fetch products: \(error.localizedDescription)")
        }
    }

    @discardableResult
    func purchase(_ product: Product) async throws -> Bool {
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            await transaction.finish()
            await updateSubscriptionStatus()
            return true
        case .userCancelled, .pending:
            return false
        @unknown default:
            return false
        }
    }

    func updateSubscriptionStatus() async {
        var activeIDs: Set<String> = []
        for await result in Transaction.currentEntitlements {
            if let transaction = try? checkVerified(result), transaction.revocationDate == nil {
                activeIDs.insert(transaction.productID)
            }
        }
        purchasedProductIDs = activeIDs
    }

    func restorePurchases() async {
        try? await AppStore.sync()
        await updateSubscriptionStatus()
    }

    /// Effective habit limit: trial users and active subscribers get NowHabits+ level;
    /// a lapsed/no subscription falls back to Basic limits.
    func effectiveMaxHabits(isTrialActive: Bool) -> Int {
        if isTrialActive { return SubscriptionTier.plus.maxHabits }
        return currentTier?.maxHabits ?? SubscriptionTier.basic.maxHabits
    }

    func effectiveXPMultiplier(isTrialActive: Bool) -> Double {
        if isTrialActive { return SubscriptionTier.plus.xpMultiplier }
        return currentTier?.xpMultiplier ?? SubscriptionTier.basic.xpMultiplier
    }

    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached {
            for await result in Transaction.updates {
                if let transaction = try? self.checkVerified(result) {
                    await transaction.finish()
                    await self.updateSubscriptionStatus()
                }
            }
        }
    }

    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified:
            throw StoreError.failedVerification
        case .verified(let safe):
            return safe
        }
    }
}

enum StoreError: Error {
    case failedVerification
}
