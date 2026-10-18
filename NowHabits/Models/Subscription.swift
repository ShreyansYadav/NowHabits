import Foundation
import SwiftUI

enum SubscriptionTier: String, Codable, CaseIterable {
    case basic
    case gold
    case plus

    var displayName: String {
        switch self {
        case .basic: return "Basic"
        case .gold: return "Gold"
        case .plus: return "NowHabits+"
        }
    }

    var monthlyFee: String {
        switch self {
        case .basic: return "$2.99/mo"
        case .gold: return "$5.99/mo"
        case .plus: return "$9.99/mo"
        }
    }

    var maxHabits: Int {
        switch self {
        case .basic: return 10
        case .gold: return 20
        case .plus: return Int.max
        }
    }

    var xpMultiplier: Double {
        switch self {
        case .basic: return 1.0
        case .gold: return 1.5
        case .plus: return 2.0
        }
    }

    var badge: String? {
        switch self {
        case .gold: return "MOST POPULAR"
        default: return nil
        }
    }

    var icon: String {
        switch self {
        case .basic: return "checkmark.seal.fill"
        case .gold: return "crown.fill"
        case .plus: return "sparkles"
        }
    }

    var accentColor: Color {
        switch self {
        case .basic: return .blue
        case .gold: return .yellow
        case .plus: return .purple
        }
    }

    var features: [String] {
        switch self {
        case .basic:
            return ["Track up to 10 habits", "Basic tracking & insights", "Standard streak tracking"]
        case .gold:
            return ["Track up to 20 habits", "1.5x XP multiplier", "Better insights & analytics", "Leaderboard boost"]
        case .plus:
            return ["Unlimited habits", "2x XP multiplier", "Deepest analytics", "Custom themes & widgets", "Priority support"]
        }
    }

    // Maps to StoreKitManager product IDs
    var productID: String {
        switch self {
        case .basic: return "com.shreyansyadav.nowhabits.app.basic.monthly"
        case .gold: return "com.shreyansyadav.nowhabits.app.gold.monthly"
        case .plus: return "com.shreyansyadav.nowhabits.app.plus.monthly"
        }
    }
}

struct SubscriptionInfo: Codable, Equatable {
    var currentTier: SubscriptionTier? = nil // nil = free trial / no subscription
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
