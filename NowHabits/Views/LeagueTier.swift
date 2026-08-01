import Foundation

enum LeagueTier: String, Codable, CaseIterable, Comparable, Identifiable {
    case bronze = "Bronze"
    case silver = "Silver"
    case gold = "Gold"
    case platinum = "Platinum"
    case diamond = "Diamond"
    case legend = "Legend"

    var id: String { rawValue }

    // Comparable by index in allCases
    static func < (lhs: LeagueTier, rhs: LeagueTier) -> Bool {
        guard let li = allCases.firstIndex(of: lhs), let ri = allCases.firstIndex(of: rhs) else { return false }
        return li < ri
    }

    static func tier(forXP xp: Int) -> LeagueTier {
        switch xp {
        case ..<500: return .bronze
        case 500..<1500: return .silver
        case 1500..<3000: return .gold
        case 3000..<5000: return .platinum
        case 5000..<8000: return .diamond
        default: return .legend
        }
    }
}
