import Foundation
import SwiftUI

struct Pet: Codable, Equatable {
    var name: String
    var level: Int
    var experience: Int
    var state: PetState
    var skin: PetSkin
    var totalHappiness: Int
    var mood: PetMood
    var accessory: PetAccessory
    var theme: PetTheme

    init(
        name: String = "Habitly",
        level: Int = 1,
        experience: Int = 0,
        state: PetState = .neutral,
        skin: PetSkin = .classic,
        totalHappiness: Int = 72,
        mood: PetMood = .curious,
        accessory: PetAccessory = .none,
        theme: PetTheme = .mist
    ) {
        self.name = name
        self.level = level
        self.experience = experience
        self.state = state
        self.skin = skin
        self.totalHappiness = totalHappiness
        self.mood = mood
        self.accessory = accessory
        self.theme = theme
    }

    var levelProgress: Double {
        Double(experience % 100) / 100.0
    }
}

enum PetState: String, Codable, CaseIterable {
    case happy
    case neutral
    case sad
    case excited

    var displayName: String {
        switch self {
        case .happy: return "Happy"
        case .neutral: return "Neutral"
        case .sad: return "Sleepy"
        case .excited: return "Excited"
        }
    }
}

enum PetMood: String, Codable, CaseIterable {
    case curious
    case playful
    case focused
    case radiant
}

enum PetSkin: String, Codable, CaseIterable {
    case classic = "Classic"
    case pixel = "Pixel"
    case aurora = "Aurora"
    case nebula = "Nebula"
    case retro = "Retro"

    var premium: Bool {
        self != .classic
    }
}

enum PetAccessory: String, Codable, CaseIterable {
    case none
    case cap
    case halo
    case scarf
    case crown
    case wings

    var displayName: String {
        switch self {
        case .none: return "Default"
        case .cap: return "Cap"
        case .halo: return "Halo"
        case .scarf: return "Scarf"
        case .crown: return "Crown"
        case .wings: return "Wings"
        }
    }

    var icon: String {
        switch self {
        case .none: return "✦"
        case .cap: return "🧢"
        case .halo: return "✨"
        case .scarf: return "🧣"
        case .crown: return "👑"
        case .wings: return "🪽"
        }
    }
}

enum PetTheme: String, Codable, CaseIterable {
    case mist
    case dawn
    case aurora
    case midnight

    var primary: Color {
        switch self {
        case .mist: return .teal
        case .dawn: return .orange
        case .aurora: return .purple
        case .midnight: return .indigo
        }
    }

    var secondary: Color {
        switch self {
        case .mist: return .cyan
        case .dawn: return .pink
        case .aurora: return .blue
        case .midnight: return .mint
        }
    }

    var glow: Color {
        switch self {
        case .mist: return .mint.opacity(0.4)
        case .dawn: return .yellow.opacity(0.35)
        case .aurora: return .purple.opacity(0.35)
        case .midnight: return .blue.opacity(0.35)
        }
    }
}

extension Pet {
    static func mock() -> Pet {
        Pet(name: "Habitly", level: 4, experience: 46, state: .happy, skin: .classic, totalHappiness: 82, mood: .playful, accessory: .cap, theme: .aurora)
    }
}
