import Foundation
import SwiftUI

enum SubscriptionTier: String, Codable, CaseIterable {
    case free
    case pro
    case max

    var displayName: String {
        switch self {
        case .free: return "Free"
        case .pro: return "Pro"
        case .max: return "Max"
        }
    }

    var setupFee: String {
        switch self {
        case .free: return "$0"
        case .pro: return "$10 one-time"
        case .max: return "$10 one-time"
        }
    }

    var monthlyFee: String {
        switch self {
        case .free: return "Free"
        case .pro: return "$2/mo"
        case .max: return "$5/mo"
        }
    }

    var maxHabits: Int {
        switch self {
        case .free: return 5
        case .pro, .max: return Int.max
        }
    }

    var features: [String] {
        switch self {
        case .free:
            return ["Up to 5 habits", "Basic pet expressions", "Standard themes"]
        case .pro:
            return ["Unlimited habits", "Full Pet Hub", "Custom themes", "Widget support"]
        case .max:
            return ["50+ animations", "Deep analytics", "35+ widgets", "Exclusive aura effects"]
        }
    }
}

struct SubscriptionInfo: Codable, Equatable {
    var currentTier: SubscriptionTier = .free
    var isTrialActive: Bool = false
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
