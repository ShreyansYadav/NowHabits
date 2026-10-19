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

    /// Authenticate the local player with Game Center.
    /// Presents Apple's sign-in sheet if the player isn't already signed in.
    @MainActor
    func authenticateUser() async {
        await withCheckedContinuation { continuation in
            let localPlayer = GKLocalPlayer.local
            var didResume = false

            localPlayer.authenticateHandler = { viewController, error in
                if let viewController {
                    // Present Apple's native Game Center sign-in sheet
                    if let rootVC = UIApplication.shared.connectedScenes
                        .compactMap({ $0 as? UIWindowScene })
                        .flatMap({ $0.windows })
                        .first(where: { $0.isKeyWindow })?.rootViewController {
                        rootVC.present(viewController, animated: true)
                    }
                    return
                }

                if let error {
                    print("Game Center Authentication Error: \(error.localizedDescription)")
                }

                self.isAuthenticated = localPlayer.isAuthenticated

                if !didResume {
                    didResume = true
                    continuation.resume()
                }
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
