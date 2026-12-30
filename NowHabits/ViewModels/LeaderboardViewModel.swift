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

    /// Initializes the view model with the current user's data.
    /// - Parameters:
    ///   - currentUserName: The display name of the current user.
    ///   - currentUserXP: The experience points of the current user.
    ///   - avatarSystemImage: The system image name for the user's avatar.
    init(currentUserName: String = "You", currentUserXP: Int = 0, avatarSystemImage: String = "person.crop.circle") {
        let league = LeagueTier.tier(forXP: currentUserXP)
        self._currentUser = Published(initialValue: User(id: UUID(), name: currentUserName, xp: currentUserXP, league: league, avatarSystemImage: avatarSystemImage))
        self._selectedLeague = Published(initialValue: league)
        self.participants = [ .user(self.currentUser) ]
    }

    /// Loads the leaderboard data and updates the current user's XP accordingly.
    /// - Parameter userXP: The new XP value for the current user.
    func loadLeaderboard(userXP: Int) {
        updateUserXP(userXP)
    }

    /// Updates the current user's XP and league, and updates the selected league accordingly.
    /// - Parameter newXP: The new XP value to set.
    func updateUserXP(_ newXP: Int) {
        currentUser.xp = newXP
        currentUser.league = LeagueTier.tier(forXP: newXP)
        selectedLeague = currentUser.league
        participants = [ .user(currentUser) ]
    }
}
