import Foundation
import Combine
import StoreKit

@MainActor
final class StoreKitManager: ObservableObject {
    static let shared = StoreKitManager()

    @Published private(set) var products: [String: Product] = [:]
    @Published private(set) var info: SubscriptionInfo
    @Published private(set) var isLoadingProducts = false
    @Published var purchaseError: String?

    private let infoKey = "pause.subscription.info.v1"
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

    var activeTier: SubscriptionTier? {
        guard let tier = info.currentTier else { return nil }
        if let expiry = info.subscriptionExpiresAt, expiry < Date() { return nil }
        return tier
    }

    var isSubscribed: Bool { activeTier != nil }
    var isPremium: Bool { isSubscribed }

    func product(for tier: SubscriptionTier, period: BillingPeriod) -> Product? {
        products[tier.productID(for: period)]
    }

    /// Whole-percent saving of annual vs. twelve monthly payments, or nil if either price is missing.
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

        let ids = SubscriptionTier.allCases.flatMap { tier in
            BillingPeriod.allCases.map { tier.productID(for: $0) }
        }

        do {
            let loaded = try await Product.products(for: ids)
            products = Dictionary(uniqueKeysWithValues: loaded.map { ($0.id, $0) })
        } catch {
            purchaseError = "Couldn't load plans. Check your connection and try again."
        }
    }

    func purchase(tier: SubscriptionTier, period: BillingPeriod) async {
        guard let product = product(for: tier, period: period) else {
            purchaseError = "That plan isn't available right now."
            return
        }

        do {
            switch try await product.purchase() {
            case .success(let result):
                await process(result)
            case .pending:
                purchaseError = "Your purchase is waiting for approval."
            case .userCancelled:
                break
            @unknown default:
                break
            }
        } catch {
            purchaseError = error.localizedDescription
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
            updated.currentTier = nil
            updated.subscriptionExpiresAt = nil
            updated.isTrialActive = false
            updated.trialStartedAt = nil
            updated.trialExpiresAt = nil
        }
        save(updated)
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
