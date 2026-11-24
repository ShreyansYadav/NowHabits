import Foundation
import StoreKit
import Observation

@Observable
@MainActor
final class StoreKitManager {
    static let shared = StoreKitManager()

    private(set) var products: [String: Product] = [:]
    private(set) var info: SubscriptionInfo
    private(set) var isLoadingProducts = false
    var purchaseError: String?

    private let infoKey = "nowhabits.subscription.info.v2"
    private var updatesTask: Task<Void, Never>?

    private init() {
        if let data = UserDefaults.standard.data(forKey: infoKey),
           let saved = try? JSONDecoder().decode(SubscriptionInfo.self, from: data) {
            info = saved
        } else {
            info = SubscriptionInfo()
        }

        updatesTask = Task { [weak self] in
            for await result in Transaction.updates {
                await self?.process(result)
            }
        }
    }

    /// Paid StoreKit entitlement tier (nil if expired or free)
    var paidTier: SubscriptionTier? {
        guard let tier = info.currentTier, tier != .free else { return nil }
        if let expiry = info.subscriptionExpiresAt, expiry < Date() { return nil }
        return tier
    }

    /// Effective tier factoring in active 7-day onboarding trial (grants Pro access during trial)
    var effectiveTier: SubscriptionTier {
        if let paid = paidTier {
            return paid
        }
        if TrialAccessManager.shared.isTrialActive {
            return .pro
        }
        return .free
    }

    var isSubscribed: Bool { paidTier != nil }
    var isPremium: Bool { effectiveTier != .free }

    func product(for tier: SubscriptionTier, period: BillingPeriod) -> Product? {
        products[tier.productID(for: period)]
    }

    func annualSavingsPercent(for tier: SubscriptionTier) -> Int? {
        guard let monthly = product(for: tier, period: .monthly),
              let annual = product(for: tier, period: .annual) else { return nil }
        let yearOfMonthly = monthly.price * 12
        guard yearOfMonthly > 0 else { return nil }
        let saving = (yearOfMonthly - annual.price) / yearOfMonthly * 100
        let percent = Int(NSDecimalNumber(decimal: saving).doubleValue.rounded())
        return percent > 0 ? percent : nil
    }

    func loadProducts() async {
        isLoadingProducts = true
        defer { isLoadingProducts = false }

        let paidTiers = SubscriptionTier.allCases.filter { $0 != .free }
        let ids = paidTiers.flatMap { tier in
            BillingPeriod.allCases.map { tier.productID(for: $0) }
        }

        do {
            let loaded = try await Product.products(for: ids)
            products = Dictionary(uniqueKeysWithValues: loaded.map { ($0.id, $0) })
        } catch {
            purchaseError = "Couldn't load NowHabits plans. Check your connection and try again."
        }
    }

    func purchase(tier: SubscriptionTier, period: BillingPeriod) async -> Bool {
        guard tier != .free else { return true }
        guard let product = product(for: tier, period: period) else {
            purchaseError = "That plan isn't available right now."
            return false
        }

        do {
            switch try await product.purchase() {
            case .success(let result):
                await process(result)
                return true
            case .pending:
                purchaseError = "Your purchase is waiting for approval."
                return false
            case .userCancelled:
                return false
            @unknown default:
                return false
            }
        } catch {
            purchaseError = error.localizedDescription
            return false
        }
    }

    func restorePurchases() async {
        do {
            try await AppStore.sync()
            await refreshEntitlements()
        } catch {
            purchaseError = "Restore failed. Try again in a moment."
        }
    }

    func refreshEntitlements() async {
        var best: (tier: SubscriptionTier, transaction: Transaction)?

        for await result in Transaction.currentEntitlements {
            guard case .verified(let transaction) = result,
                  transaction.revocationDate == nil,
                  let parsed = SubscriptionTier.parse(productID: transaction.productID) else { continue }

            if best == nil || parsed.tier > best!.tier {
                best = (parsed.tier, transaction)
            }
        }

        var updated = info
        if let best {
            let isTrial = best.transaction.offer?.type == .introductory
            updated.currentTier = best.tier
            updated.subscriptionExpiresAt = best.transaction.expirationDate
            updated.isTrialActive = isTrial
            updated.trialStartedAt = isTrial ? best.transaction.purchaseDate : nil
            updated.trialExpiresAt = isTrial ? best.transaction.expirationDate : nil
        } else {
            updated.currentTier = .free
            updated.subscriptionExpiresAt = nil
            updated.isTrialActive = false
            updated.trialStartedAt = nil
            updated.trialExpiresAt = nil
        }
        save(updated)

        // Automatically degrade Exclusive features if user downgraded
        ThemeManager.shared.enforcePlanEntitlements(for: effectiveTier)
    }

    private func process(_ result: VerificationResult<Transaction>) async {
        guard case .verified(let transaction) = result else { return }

        if let parsed = SubscriptionTier.parse(productID: transaction.productID) {
            recordPurchase(transaction, tier: parsed.tier)
        }
        await transaction.finish()
        await refreshEntitlements()
    }

    private func recordPurchase(_ transaction: Transaction, tier: SubscriptionTier) {
        guard !info.purchaseHistory.contains(where: {
            $0.productID == transaction.productID && $0.date == transaction.purchaseDate
        }) else { return }

        var updated = info
        updated.purchaseHistory.append(
            Purchase(
                id: UUID(),
                productID: transaction.productID,
                amount: NSDecimalNumber(decimal: transaction.price ?? 0).doubleValue,
                tier: tier,
                date: transaction.purchaseDate
            )
        )
        save(updated)
    }

    private func save(_ updated: SubscriptionInfo) {
        info = updated
        if let data = try? JSONEncoder().encode(updated) {
            UserDefaults.standard.set(data, forKey: infoKey)
        }
    }
}
