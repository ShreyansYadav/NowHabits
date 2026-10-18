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
import os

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
    private let logger = Logger(subsystem: "com.nowhabits.app", category: "Leaderboard")

    var leaderboardEntries: [LeaderboardEntry] = [] {
        didSet {
            // Avoid redundant updates when content is equal
            if oldValue == leaderboardEntries { leaderboardEntries = oldValue }
        }
    }
    var isLoading = false {
        didSet { if oldValue == isLoading { isLoading = oldValue } }
    }
    
    // REPLACE WITH YOUR ACTUAL LEADERBOARD ID FROM APP STORE CONNECT
    let leaderboardID = "com.nowhabits.totalxp"

    private init() {}

    /// Loads Game Center scores and merges them with dynamic NPCs
    @MainActor
    func loadLeaderboard(userXP: Int) async {
        isLoading = true
        let started = Date()
        defer { 
            isLoading = false
            logger.debug("Leaderboard loaded in \(Date().timeIntervalSince(started), format: .fixed(precision: 3))s with \(self.leaderboardEntries.count) entries")
        }

        var realEntries: [LeaderboardEntry] = []

        // 1. Fetch real Game Center scores
        if GKLocalPlayer.local.isAuthenticated {
            do {
                let leaderboards = try await GKLeaderboard.loadLeaderboards(IDs: [leaderboardID])
                if let mainLeaderboard = leaderboards.first {
                    let (_, entries, _) = try await mainLeaderboard.loadEntries(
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
                logger.error("Game Center fetch failed or empty: \(error.localizedDescription, privacy: .public)")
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
        let npcEntries = generateDynamicNPCs(count: neededNPCs)

        // 4. Combine real users + NPCs and sort by highest XP
        let newEntries = (realEntries + npcEntries).sorted { $0.xp > $1.xp }
        if newEntries != self.leaderboardEntries {
            self.leaderboardEntries = newEntries
        }
    }

    /// Generates realistic NPCs whose XP grows day by day
    private func generateDynamicNPCs(count: Int) -> [LeaderboardEntry] {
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

        var npcs: [LeaderboardEntry] = []
        npcs.reserveCapacity(min(count, npcPool.count))

        for i in 0..<min(count, npcPool.count) {
            let (name, icon) = npcPool[i]
            let totalNPCXP = LeaderboardXPModel.staggeredBotXP(index: i, botCount: count)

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
