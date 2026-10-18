//  LeaderboardView.swift
//  NowHabits

import SwiftUI
import SwiftData
import GameKit

struct LeaderboardView: View {
    @Query(sort: \Habit.completedDays, order: .reverse) private var habits: [Habit]
    
    // Use a shared instance manager rather than storing large arrays or heavy data in state
    @State private var leaderboardManager = DynamicLeaderboardManager.shared

    private var totalStreakDays: Int { habits.reduce(0) { $0 + $1.completedDays } }
    private var totalXP: Int { totalStreakDays * 25 }

    var body: some View {
        NavigationStack {
            ZStack {
                // Background Light Gradient
                LinearGradient(
                    colors: [Color(.systemGroupedBackground), Color.purple.opacity(0.05)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        
                        // MARK: - User XP Header Banner
                        VStack(spacing: 12) {
                            HStack {
                                Text("GLOBAL STANDINGS")
                                    .font(.system(size: 11, weight: .black, design: .rounded))
                                    .foregroundStyle(.purple)
                                Spacer()
                                Text("\(totalXP) XP")
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundStyle(.primary)
                            }

                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Compete Daily")
                                        .font(.system(size: 20, weight: .black, design: .rounded))
                                    Text("Gain XP every day by completing your habits!")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Button {
                                    GameCenterManager.shared.showGameCenterDashboard()
                                } label: {
                                    HStack(spacing: 4) {
                                        Image(systemName: "gamecontroller.fill")
                                        Text("Game Center")
                                    }
                                    .font(.caption.weight(.bold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color.purple.gradient, in: Capsule())
                                    .foregroundStyle(.white)
                                }
                            }
                        }
                        .padding(16)
                        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 20))
                        .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                        // MARK: - Top 3 Podium Cards
                        // Performance note: Only rendering top 3 leaderboard entries keeps UI lightweight
                        if leaderboardManager.leaderboardEntries.count >= 3 {
                            HStack(alignment: .bottom, spacing: 10) {
                                DynamicPodiumCard(rank: 2, entry: leaderboardManager.leaderboardEntries[1], height: 110)
                                DynamicPodiumCard(rank: 1, entry: leaderboardManager.leaderboardEntries[0], height: 135)
                                DynamicPodiumCard(rank: 3, entry: leaderboardManager.leaderboardEntries[2], height: 95)
                            }
                        }

                        // MARK: - Full Leaderboard List (Players + NPCs)
                        VStack(alignment: .leading, spacing: 10) {
                            Text("ALL PLAYERS & COMPETITORS")
                                .font(.system(size: 11, weight: .black, design: .rounded))
                                .foregroundStyle(.secondary)
                                .padding(.horizontal, 4)

                            if leaderboardManager.isLoading {
                                ProgressView()
                                    .frame(maxWidth: .infinity, minHeight: 100)
                            } else {
                                // LazyVStack used for better memory management with potential large data sets
                                // Note: Keep leaderboard entries minimal or paginate if list grows large for smooth scrolling
                                LazyVStack(spacing: 8) {
                                    ForEach(leaderboardManager.leaderboardEntries.indices, id: \.self) { i in
                                        let entry = leaderboardManager.leaderboardEntries[i]
                                        LeaderboardRowView(rank: i + 1, entry: entry)
                                    }
                                }
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("Leaderboard")
            .navigationBarTitleDisplayMode(.inline)

            // Performance: Load leaderboard data on appear asynchronously to avoid blocking UI thread
            .task(id: totalXP) {
                await loadLeaderboardData()
            }
            // Additional .onAppear to perform any heavy setup if needed off main thread
            .onAppear {
                // Placeholder for any additional setup off main thread if required in future
            }
            // Clear cached leaderboard entries on disappear to free memory if applicable
            .onDisappear {
                leaderboardManager.clearCachedEntries()
            }
        }
    }

    // MARK: - Helper Async Function for loading leaderboard data
    private func loadLeaderboardData() async {
        await GameCenterManager.shared.authenticateUser()
        await GameCenterManager.shared.submitScore(totalXP)
        await leaderboardManager.loadLeaderboard(userXP: totalXP)
    }
}

// MARK: - Dynamic Podium Card
struct DynamicPodiumCard: View {
    let rank: Int
    let entry: LeaderboardEntry
    let height: CGFloat

    private var rankColor: Color {
        switch rank {
        case 1: return .yellow
        case 2: return Color(white: 0.6)
        default: return .orange
        }
    }

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(rankColor.opacity(0.2))
                    .frame(width: 34, height: 34)

                Text("#\(rank)")
                    .font(.system(size: 13, weight: .black, design: .rounded))
                    .foregroundStyle(rankColor)
            }

            Text(entry.name)
                .font(.system(size: 12, weight: .bold))
                .lineLimit(1)

            Text("\(entry.xp) XP")
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
        .padding(.vertical, 8)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
        .shadow(color: Color.black.opacity(0.03), radius: 6, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(rankColor.opacity(0.3), lineWidth: 1)
        )
    }
}

// MARK: - Leaderboard Row View
struct LeaderboardRowView: View {
    let rank: Int
    let entry: LeaderboardEntry

    var body: some View {
        HStack(spacing: 12) {
            Text("\(rank)")
                .font(.system(size: 14, weight: .black, design: .rounded))
                .foregroundStyle(.secondary)
                .frame(width: 24)

            Image(systemName: entry.avatarIcon)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(entry.isNPC ? .purple : .blue)
                .frame(width: 32, height: 32)
                .background((entry.isNPC ? Color.purple : Color.blue).opacity(0.12), in: Circle())

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(entry.name)
                        .font(.system(size: 14, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.primary)

                    if entry.isNPC {
                        Text("BOT")
                            .font(.system(size: 8, weight: .bold))
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.primary.opacity(0.06), in: Capsule())
                    }
                }
            }

            Spacer()

            Text("\(entry.xp) XP")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.purple.opacity(0.08), in: Capsule())
                .foregroundStyle(.purple)
        }
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16))
        .shadow(color: Color.black.opacity(0.02), radius: 4, x: 0, y: 2)
    }
}

extension DynamicLeaderboardManager {
    /// Clear cached entries to free memory when leaderboard view disappears
    func clearCachedEntries() {
        if !leaderboardEntries.isEmpty { leaderboardEntries.removeAll(keepingCapacity: true) }
    }
}

#Preview {
    LeaderboardView()
        .modelContainer(for: Habit.self, inMemory: true)
}

