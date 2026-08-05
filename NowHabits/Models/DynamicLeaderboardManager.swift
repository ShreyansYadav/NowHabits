//
//  DynamicLeaderboardManager.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 05/08/26.
//

//  DynamicLeaderboardManager.swift
//  NowHabits

import Foundation
import GameKit
import Observation

struct LeaderboardEntry: Identifiable, Equatable {
    let id: String
    let name: String
    let xp: Int
    let isNPC: Bool
    let avatarIcon: String
}

@Observable
final class DynamicLeaderboardManager {
    static let shared = DynamicLeaderboardManager()

    var leaderboardEntries: [LeaderboardEntry] = []
    var isLoading = false
    
    // REPLACE WITH YOUR ACTUAL LEADERBOARD ID FROM APP STORE CONNECT
    let leaderboardID = "com.nowhabits.totalxp"

    private init() {}

    /// Loads Game Center scores and merges them with dynamic NPCs
    @MainActor
    func loadLeaderboard(userXP: Int) async {
        isLoading = true
        defer { isLoading = false }

        var realEntries: [LeaderboardEntry] = []

        // 1. Fetch real Game Center scores
        if GKLocalPlayer.local.isAuthenticated {
            do {
                let leaderboards = try await GKLeaderboard.loadLeaderboards(IDs: [leaderboardID])
                if let mainLeaderboard = leaderboards.first {
                    let (localPlayerEntry, entries, _) = try await mainLeaderboard.loadEntries(
                        for: .global,
                        timeScope: .allTime,
                        range: NSRange(location: 1, length: 15)
                    )
                    
                    for entry in entries {
                        realEntries.append(
                            LeaderboardEntry(
                                id: entry.player.gamePlayerID,
                                name: entry.player.displayName,
                                xp: entry.score,
                                isNPC: false,
                                avatarIcon: "person.crop.circle.fill"
                            )
                        )
                    }
                }
            } catch {
                print("Game Center fetch failed or empty: \(error.localizedDescription)")
            }
        }

        // 2. Add current local user if not present
        let currentUserName = GKLocalPlayer.local.isAuthenticated ? GKLocalPlayer.local.displayName : "You"
        if !realEntries.contains(where: { $0.name == currentUserName }) {
            realEntries.append(
                LeaderboardEntry(
                    id: "local_user",
                    name: currentUserName,
                    xp: userXP,
                    isNPC: false,
                    avatarIcon: "person.circle.fill"
                )
            )
        }

        // 3. Generate dynamic NPCs to ensure at least 10-15 entries on the leaderboard
        let targetTotalCount = 12
        let neededNPCs = max(0, targetTotalCount - realEntries.count)
        let npcEntries = generateDynamicNPCs(count: neededNPCs, userXP: userXP)

        // 4. Combine real users + NPCs and sort by highest XP
        let combined = (realEntries + npcEntries)
        self.leaderboardEntries = combined.sorted(by: { $0.xp > $1.xp })
    }

    /// Generates realistic NPCs whose XP grows day by day
    private func generateDynamicNPCs(count: Int, userXP: Int) -> [LeaderboardEntry] {
        let npcPool = [
            ("Alex R.", "bolt.fill"),
            ("Jordan M.", "flame.fill"),
            ("Taylor S.", "star.fill"),
            ("Morgan K.", "crown.fill"),
            ("Sam P.", "sparkles"),
            ("Chris D.", "shield.fill"),
            ("Riley B.", "trophy.fill"),
            ("Casey W.", "target"),
            ("Dakota L.", "waveform"),
            ("Skyler T.", "heart.fill")
        ]

        // Calculate days passed in current year to increase NPC XP every day
        let dayOfYear = Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1
        
        var npcs: [LeaderboardEntry] = []

        for i in 0..<min(count, npcPool.count) {
            let (name, icon) = npcPool[i]
            
            // Base XP + daily growth (e.g., 25–75 XP per day) + offset based on index
            let dailyGrowth = dayOfYear * (35 + (i * 12))
            let baseXP = 150 + (100 * (npcPool.count - i))
            let totalNPCXP = baseXP + dailyGrowth

            npcs.append(
                LeaderboardEntry(
                    id: "npc_\(i)",
                    name: name,
                    xp: totalNPCXP,
                    isNPC: true,
                    avatarIcon: icon
                )
            )
        }

        return npcs
    }
}
