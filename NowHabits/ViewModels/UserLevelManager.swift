import SwiftUI

enum RankTier: String, CaseIterable {
    case bronze = "Bronze I"
    case silver = "Silver II"
    case gold = "Gold III"
    case platinum = "Platinum IV"
    case diamond = "Diamond V"
    case lockedLegend = "LOCKED Legend"
    
    var icon: String {
        switch self {
        case .bronze: return "shield.fill"
        case .silver: return "shield.hollow"
        case .gold: return "crown.fill"
        case .platinum: return "sparkles"
        case .diamond: return "rhombus.fill"
        case .lockedLegend: return "flame.circle.fill"
        }
    }
    
    var badgeColor: Color {
        switch self {
        case .bronze: return .brown
        case .silver: return .gray
        case .gold: return .orange
        case .platinum: return .cyan
        case .diamond: return .blue
        case .lockedLegend: return .purple
        }
    }
}

@Observable
final class UserLevelManager {
    var totalXP: Int = 180
    var currentLevel: Int = 2
    var currentStreak: Int = 4
    
    var xpForNextLevel: Int {
        currentLevel * 100
    }
    
    var levelProgress: Double {
        let xpInCurrentLevel = totalXP % 100
        return Double(xpInCurrentLevel) / 100.0
    }
    
    var currentRank: RankTier {
        switch currentLevel {
        case 1...3: return .bronze
        case 4...7: return .silver
        case 8...12: return .gold
        case 13...20: return .platinum
        case 21...30: return .diamond
        default: return .lockedLegend
        }
    }
    
    func addXP(_ points: Int) {
        totalXP += points
        let newLevel = (totalXP / 100) + 1
        if newLevel > currentLevel {
            currentLevel = newLevel
        }
    }
    
    func removeXP(_ points: Int) {
        totalXP = max(0, totalXP - points)
        currentLevel = (totalXP / 100) + 1
    }
}
