import Foundation
import SwiftUI

protocol LeaderboardParticipantProtocol: Identifiable {
    var id: UUID { get }
    var name: String { get }
    var xp: Int { get }
    var league: LeagueTier { get }
    var avatarSystemImage: String { get }
    var isBot: Bool { get }
}

struct User: LeaderboardParticipantProtocol, Codable, Hashable {
    let id: UUID
    var name: String
    var xp: Int
    var league: LeagueTier
    var avatarSystemImage: String
    let isBot: Bool = false
}

struct Bot: LeaderboardParticipantProtocol, Codable, Hashable {
    let id: UUID
    var name: String
    var xp: Int
    var league: LeagueTier
    var avatarSystemImage: String
    let isBot: Bool = true
}

// Unified enum to use in ForEach with stable identity and differentiation
enum LeaderboardParticipant: Identifiable, Hashable {
    case user(User)
    case bot(Bot)

    var id: UUID {
        switch self {
        case .user(let u): return u.id
        case .bot(let b): return b.id
        }
    }

    var name: String {
        switch self {
        case .user(let u): return u.name
        case .bot(let b): return b.name
        }
    }

    var xp: Int {
        switch self {
        case .user(let u): return u.xp
        case .bot(let b): return b.xp
        }
    }

    var league: LeagueTier {
        switch self {
        case .user(let u): return u.league
        case .bot(let b): return b.league
        }
    }

    var avatarSystemImage: String {
        switch self {
        case .user(let u): return u.avatarSystemImage
        case .bot(let b): return b.avatarSystemImage
        }
    }

    var isBot: Bool {
        switch self {
        case .user: return false
        case .bot: return true
        }
    }
}
