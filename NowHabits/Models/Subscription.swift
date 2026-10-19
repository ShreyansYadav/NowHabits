import Foundation
import SwiftUI

enum BillingPeriod: String, Codable, CaseIterable, Identifiable {
    case monthly
    case annual

    var id: String { rawValue }
    var label: String { self == .monthly ? "Monthly" : "Annual" }
}

enum SubscriptionTier: String, Codable, CaseIterable, Comparable {
    case natural
    case executive
    case ultra

    var displayName: String {
        switch self {
        case .natural: return "Natural"
        case .executive: return "Executive"
        case .ultra: return "Ultra"
        }
    }

    var maxShieldedApps: Int {
        switch self {
        case .natural: return 10
        case .executive: return 20
        case .ultra: return Int.max
        }
    }

    var xpMultiplier: Double {
        switch self {
        case .natural: return 1.0
        case .executive: return 1.5
        case .ultra: return 2.0
        }
    }

    var maxHabits: Int {
        switch self {
        case .natural: return 5
        case .executive: return 20
        case .ultra: return Int.max
        }
    }

    var badge: String? {
        switch self {
        case .executive: return "MOST POPULAR"
        default: return nil
        }
    }

    var icon: String {
        switch self {
        case .natural: return "checkmark.seal.fill"
        case .executive: return "crown.fill"
        case .ultra: return "sparkles"
        }
    }

    var accentColor: Color {
        switch self {
        case .natural: return .blue
        case .executive: return .yellow
        case .ultra: return .purple
        }
    }

    var features: [String] {
        switch self {
        case .natural:
            return ["Shield up to 10 apps", "Friction screen with delay and reason", "Weekly summary and streaks", "Global leaderboard"]
        case .executive:
            return ["Shield up to 20 apps", "1.5x XP multiplier", "Executive shield skins and nameplates", "League season rewards"]
        case .ultra:
            return ["Unlimited shielded apps", "2x XP multiplier", "Full shield and nameplate catalog", "Ultra-exclusive awards"]
        }
    }

    static func < (lhs: SubscriptionTier, rhs: SubscriptionTier) -> Bool {
        allCases.firstIndex(of: lhs)! < allCases.firstIndex(of: rhs)!
    }

    func productID(for period: BillingPeriod) -> String {
        "com.shreyans.Pause.\(rawValue).\(period.rawValue)"
    }

    static func parse(productID: String) -> (tier: SubscriptionTier, period: BillingPeriod)? {
        for tier in allCases {
            for period in BillingPeriod.allCases where tier.productID(for: period) == productID {
                return (tier, period)
            }
        }
        return nil
    }
}

struct SubscriptionInfo: Codable, Equatable {
    var currentTier: SubscriptionTier? = nil
    var isTrialActive: Bool = false
    var trialStartedAt: Date?
    var trialExpiresAt: Date?
    var subscriptionExpiresAt: Date?
    var purchaseHistory: [Purchase] = []
}

struct Purchase: Codable, Identifiable, Equatable {
    let id: UUID
    let productID: String
    let amount: Double
    let tier: SubscriptionTier
    let date: Date
}
