//
//  LeaderboardViewModel.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 31/07/2026.
//

import Foundation
import SwiftUI
import Combine

final class GlobalLeaderboardViewModel: ObservableObject {
    @Published private(set) var participants: [LeaderboardParticipant] = []
    @Published var selectedLeague: LeagueTier = .bronze
    @Published private(set) var currentUser: User

    init(currentUserName: String = "You", currentUserXP: Int = 0, avatarSystemImage: String = "person.crop.circle") {
        let league = LeagueTier.tier(forXP: currentUserXP)
        // Initialize currentUser first
        self._currentUser = Published(initialValue: User(id: UUID(), name: currentUserName, xp: currentUserXP, league: league, avatarSystemImage: avatarSystemImage))
        // Initialize selectedLeague next
        self._selectedLeague = Published(initialValue: league)
        // Prepare initial bots and participants locally
        var initialBots: [Bot] = []
        initialBots.reserveCapacity(9)
        for i in 0..<9 {
            let xp = LeaderboardXPModel.staggeredBotXP(index: i, botCount: 9)
            let botLeague = LeagueTier.tier(forXP: xp)
            let name = GlobalLeaderboardViewModel.sampleBotNames[i % GlobalLeaderboardViewModel.sampleBotNames.count]
            let avatar = GlobalLeaderboardViewModel.sampleBotAvatars[i % GlobalLeaderboardViewModel.sampleBotAvatars.count]
            initialBots.append(Bot(id: UUID(), name: name, xp: xp, league: botLeague, avatarSystemImage: avatar))
        }
        var combined: [LeaderboardParticipant] = initialBots.map { .bot($0) }
        combined.append(.user(self.currentUser))
        combined.sort { lhs, rhs in
            if lhs.xp == rhs.xp { return lhs.name < rhs.name }
            return lhs.xp > rhs.xp
        }
        self._participants = Published(initialValue: combined)
    }

    func loadLeaderboard(userXP: Int) {
        updateUserXP(userXP)
    }

    func updateUserXP(_ newXP: Int) {
        currentUser.xp = newXP
        currentUser.league = LeagueTier.tier(forXP: newXP)
        regenerateRoster()
        selectedLeague = currentUser.league
    }

    func regenerateRoster(botCount: Int = 9) {
        var bots: [Bot] = []
        bots.reserveCapacity(botCount)
        for i in 0..<botCount {
            let xp = LeaderboardXPModel.staggeredBotXP(index: i, botCount: botCount)
            let league = LeagueTier.tier(forXP: xp)
            let name = GlobalLeaderboardViewModel.sampleBotNames[i % GlobalLeaderboardViewModel.sampleBotNames.count]
            let avatar = GlobalLeaderboardViewModel.sampleBotAvatars[i % GlobalLeaderboardViewModel.sampleBotAvatars.count]
            bots.append(Bot(id: UUID(), name: name, xp: xp, league: league, avatarSystemImage: avatar))
        }
        assembleRoster(bots: bots)
    }

    private func assembleRoster(bots: [Bot]) {
        var combined: [LeaderboardParticipant] = bots.map { .bot($0) }
        combined.append(.user(currentUser))
        combined.sort { lhs, rhs in
            if lhs.xp == rhs.xp {
                return lhs.name < rhs.name
            }
            return lhs.xp > rhs.xp
        }
        self.participants = combined
    }

    static let sampleBotNames: [String] = [
        "Aurora", "Blaze", "Comet", "Dune", "Echo", "Frost", "Gale", "Halo", "Ion", "Jolt",
        "Kite", "Lumen", "Mistral", "Nova", "Onyx", "Pulse", "Quill", "Rune", "Sol", "Terra"
    ]

    static let sampleBotAvatars: [String] = [
        "face.smiling", "figure.wave.circle", "bolt.circle", "flame.circle", "moon.circle", "sun.max.circle",
        "leaf.circle", "tortoise.circle", "hare.circle", "globe.americas"
    ]
}

