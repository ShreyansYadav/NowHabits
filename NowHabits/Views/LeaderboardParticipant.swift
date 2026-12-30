import Foundation
import SwiftUI

protocol LeaderboardParticipantProtocol: Identifiable {
    var id: UUID { get }
    var name: String { get }
    var xp: Int { get }
    var league: LeagueTier { get }
    var avatarSystemImage: String { get }
}

struct User: LeaderboardParticipantProtocol, Codable, Hashable {
    let id: UUID
    var name: String
    var xp: Int
    var league: LeagueTier
    var avatarSystemImage: String
}
