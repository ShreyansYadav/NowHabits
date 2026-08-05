//  GameCenterManager.swift
//  NowHabits

import SwiftUI
import GameKit
import Observation

@Observable
final class GameCenterManager {
    static let shared = GameCenterManager()
    
    var isAuthenticated: Bool = false
    
    private init() {}
    
    /// Authenticate the local player with Game Center
    @MainActor
    func authenticateUser() async {
        let localPlayer = GKLocalPlayer.local
        
        localPlayer.authenticateHandler = { vc, error in
            if let error = error {
                print("Game Center Authentication Error: \(error.localizedDescription)")
                return
            }
            
            if localPlayer.isAuthenticated {
                self.isAuthenticated = true
            }
        }
    }
    
    /// Submit user's total XP to the Game Center Leaderboard
    func submitScore(_ score: Int, leaderboardID: String = "com.nowhabits.totalxp") async {
        guard GKLocalPlayer.local.isAuthenticated else { return }
        
        do {
            try await GKLeaderboard.submitScore(
                score,
                context: 0,
                player: GKLocalPlayer.local,
                leaderboardIDs: [leaderboardID]
            )
        } catch {
            print("Failed to submit score to Game Center: \(error.localizedDescription)")
        }
    }
    
    /// Opens the modern native Game Center Dashboard using GKAccessPoint
    @MainActor
    func showGameCenterDashboard() {
        guard GKLocalPlayer.local.isAuthenticated else { return }
        
        GKAccessPoint.shared.trigger(state: .leaderboards) {
            // Callback when user exits the Game Center dashboard overlay
        }
    }
}
