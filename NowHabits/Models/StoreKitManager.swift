//
//  StoreKitManager.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 05/08/26.
//

//  StoreKitManager.swift
//  NowHabits

import Foundation
import StoreKit
import Observation

@Observable
final class StoreKitManager {
    static let shared = StoreKitManager()

    // Replace with your Product IDs configured in App Store Connect / StoreKit Configuration file
    let productIDs = [
        "com.nowhabits.premium.monthly",
        "com.nowhabits.premium.yearly",
        "com.nowhabits.streakfreeze",
        "com.nowhabits.tip.small"
    ]

    var products: [Product] = []
    var isPremium: Bool = false
    var streakFreezeCount: Int = 0

    private var transactionListener: Task<Void, Error>?

    private init() {
        transactionListener = listenForTransactions()
        Task {
            await fetchProducts()
            await updateSubscriptionStatus()
        }
    }

    deinit {
        transactionListener?.cancel()
    }

    /// Fetch products from App Store
    @MainActor
    func fetchProducts() async {
        do {
            products = try await Product.products(for: productIDs)
        } catch {
            print("Failed to load products: \(error.localizedDescription)")
        }
    }

    /// Purchase a product
    @MainActor
    func purchase(_ product: Product) async throws -> Bool {
        let result = try await product.purchase()

        switch result {
        case .success(let verification):
            let transaction = try checkVerified(verification)
            
            // Handle consumable/non-consumable logic
            if transaction.productID == "com.nowhabits.streakfreeze" {
                streakFreezeCount += 1
            }
            
            await transaction.finish()
            await updateSubscriptionStatus()
            return true

        case .userCancelled, .pending:
            return false

        @unknown default:
            return false
        }
    }

    /// Check verified transaction state
    private func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error):
            throw error
        case .verified(let safe):
            return safe
        }
    }

    /// Monitor active subscriptions
    @MainActor
    func updateSubscriptionStatus() async {
        var active = false
        for await result in Transaction.currentEntitlements {
            if case .verified(let transaction) = result {
                if transaction.revocationDate == nil {
                    if transaction.productID.contains("premium") {
                        active = true
                    }
                }
            }
        }
        self.isPremium = active
    }

    /// Listen for background App Store transactions
    private func listenForTransactions() -> Task<Void, Error> {
        Task.detached {
            for await result in Transaction.updates {
                if case .verified(let transaction) = result {
                    await transaction.finish()
                    await self.updateSubscriptionStatus()
                }
            }
        }
    }
}

