import Foundation
import SwiftUI

enum BillingPeriod: String, Codable, CaseIterable, Identifiable, Sendable {
    case monthly
    case annual

    var id: String { rawValue }
    var label: String { self == .monthly ? "Monthly" : "Annual" }
}

enum SubscriptionTier: String, Codable, CaseIterable, Comparable, Identifiable, Sendable {
    case free
    case pro
    case exclusive

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .free: return "Free"
        case .pro: return "Pro"
        case .exclusive: return "Exclusive"
        }
    }

    var maxHabits: Int {
        switch self {
        case .free: return 3
        case .pro: return 25
        case .exclusive: return Int.max
        }
    }

    var xpMultiplier: Double {
        switch self {
        case .free: return 1.0
        case .pro: return 1.5
        case .exclusive: return 2.0
        }
    }

    var canUseCustomTheme: Bool {
        self == .exclusive
    }

    var canUseCustomBanners: Bool {
        self == .exclusive
    }

    var canAccessFullAnalytics: Bool {
        self == .pro || self == .exclusive
    }

    var badge: String? {
        switch self {
        case .pro: return "MOST POPULAR"
        case .exclusive: return "CUSTOM STUDIO"
        case .free: return nil
        }
    }

    var icon: String {
        switch self {
        case .free: return "checkmark.circle.fill"
        case .pro: return "crown.fill"
        case .exclusive: return "sparkles"
        }
    }

    var accentColor: Color {
        switch self {
        case .free: return .blue
        case .pro: return .purple
        case .exclusive: return .orange
        }
    }

    
    
    var features: [String] {
        switch self {
        case .free:
            return [
                "Track up to 3 active habits",
                "Daily streak & contribution grid",
                "Light & Dark mode support",
                "Global leaderboard access"
            ]
        case .pro:
            return [
                "Track up to 25 active habits",
                "1.5x XP boost on every completion",
                "Full time-filtered analytics & trends",
                "Smart daily habit reminders"
            ]
        case .exclusive:
            return [
                "Unlimited active habits",
                "2.0x XP boost & Exclusive badge",
                "Custom App Color Theme Studio",
                "Custom Habit Banners & Accent Gradients"
            ]
        }
    }

    static func < (lhs: SubscriptionTier, rhs: SubscriptionTier) -> Bool {
        allCases.firstIndex(of: lhs)! < allCases.firstIndex(of: rhs)!
    }

    func productID(for period: BillingPeriod) -> String {
        "com.shreyans.NowHabits.\(rawValue).\(period.rawValue)"
    }

    static func parse(productID: String) -> (tier: SubscriptionTier, period: BillingPeriod)? {
        for tier in allCases where tier != .free {
            for period in BillingPeriod.allCases where tier.productID(for: period) == productID {
                return (tier, period)
            }
        }
        return nil
    }
}

struct SubscriptionInfo: Codable, Equatable, Sendable {
    var currentTier: SubscriptionTier? = nil
    var isTrialActive: Bool = false
    var trialStartedAt: Date?
    var trialExpiresAt: Date?
    var subscriptionExpiresAt: Date?
    var purchaseHistory: [Purchase] = []
}

struct Purchase: Codable, Identifiable, Equatable, Sendable {
    let id: UUID
    let productID: String
    let amount: Double
    let tier: SubscriptionTier
    let date: Date
}
