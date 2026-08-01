//
//  LeaderboardView.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 31/07/2026.
//

import SwiftUI

struct LeaderboardView: View {
    @ObservedObject var subscriptionVM: SubscriptionViewModel
    @StateObject private var viewModel = GlobalLeaderboardViewModel()
    @State private var levelManager = UserLevelManager()

    // Filter participants based on selected league tier chip
    private var filteredParticipants: [LeaderboardParticipant] {
        viewModel.participants.filter { $0.league == viewModel.selectedLeague }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()

                VStack(spacing: 12) {
                    // MARK: - Level Progress Banner
                    VStack(spacing: 10) {
                        HStack {
                            HStack(spacing: 6) {
                                Image(systemName: viewModel.currentUser.leagueIcon)
                                    .foregroundStyle(viewModel.currentUser.leagueThemeColor)
                                Text(viewModel.currentUser.league.rawValue)
                                    .font(.subheadline.weight(.bold))
                            }

                            Spacer()

                            Text("Level \(levelManager.currentLevel)")
                                .font(.headline.weight(.black))
                                .foregroundStyle(.purple)
                        }

                        ProgressView(value: levelManager.levelProgress)
                            .tint(.purple)
                            .scaleEffect(x: 1, y: 2, anchor: .center)
                            .clipShape(Capsule())

                        HStack {
                            Text("\(levelManager.totalXP) XP Total")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(levelManager.xpForNextLevel - (levelManager.totalXP % 100)) XP to Level Up")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.purple)
                        }
                    }
                    .padding()
                    .background(Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .padding(.horizontal)
                    .padding(.top, 8)

                    // MARK: - League Selector Chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 10) {
                            ForEach(LeagueTier.allCases) { tier in
                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        viewModel.selectedLeague = tier
                                    }
                                } label: {
                                    HStack(spacing: 6) {
                                        Image(systemName: tier.icon)
                                        Text(tier.rawValue)
                                            .font(.caption.weight(.bold))
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(viewModel.selectedLeague == tier ? tier.themeColor : Color(.secondarySystemGroupedBackground))
                                    .foregroundStyle(viewModel.selectedLeague == tier ? .white : .primary)
                                    .clipShape(Capsule())
                                }
                            }
                        }
                        .padding(.horizontal)
                    }

                    // MARK: - Rankings Scroll Area (Podium + List)
                    ScrollView {
                        VStack(spacing: 16) {
                            // Display Podium if the selected league has at least 3 participants
                            if filteredParticipants.count >= 3 {
                                PodiumHeaderView(participants: Array(filteredParticipants.prefix(3)))
                                    .padding(.horizontal)
                                    .padding(.top, 8)
                            }

                            // Remaining Ranks List (Rank 4+)
                            LazyVStack(spacing: 8) {
                                let remainder = filteredParticipants.count > 3 ? Array(filteredParticipants.dropFirst(3)) : filteredParticipants
                                let startIndex = filteredParticipants.count >= 3 ? 4 : 1

                                ForEach(Array(remainder.enumerated()), id: \.element.id) { index, participant in
                                    let rank = startIndex + index

                                    HStack(spacing: 14) {
                                        Text("\(rank)")
                                            .font(.headline.weight(.black))
                                            .foregroundStyle(.secondary)
                                            .frame(width: 24)

                                        Image(systemName: participant.avatarSystemImage)
                                            .foregroundStyle(participant.league.themeColor)
                                            .font(.title3)

                                        VStack(alignment: .leading, spacing: 2) {
                                            HStack(spacing: 6) {
                                                Text(participant.name)
                                                    .font(.subheadline.weight(.bold))

                                                if participant.isBot {
                                                    Text("BOT")
                                                        .font(.system(size: 8, weight: .bold))
                                                        .padding(.horizontal, 4)
                                                        .padding(.vertical, 2)
                                                        .background(Color.secondary.opacity(0.2))
                                                        .clipShape(Capsule())
                                                }

                                                if case .user = participant {
                                                    Text("YOU")
                                                        .font(.system(size: 8, weight: .bold))
                                                        .padding(.horizontal, 6)
                                                        .padding(.vertical, 2)
                                                        .background(Color.purple.opacity(0.2))
                                                        .clipShape(Capsule())
                                                        .foregroundStyle(.purple)
                                                }
                                            }

                                            Text(participant.league.rawValue)
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }

                                        Spacer()

                                        Text("\(participant.xp) XP")
                                            .font(.subheadline.weight(.black))
                                            .foregroundStyle(.purple)
                                    }
                                    .padding()
                                    .background({ () -> Color in
                                        switch participant {
                                        case .user: return Color.purple.opacity(0.1)
                                        case .bot: return Color(.secondarySystemGroupedBackground)
                                        }
                                    }())
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 16)
                                            .stroke({ () -> Color in
                                                switch participant {
                                                case .user: return Color.purple
                                                case .bot: return Color.clear
                                                }
                                            }(), lineWidth: 1.5)
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                }
                            }
                            .padding(.horizontal)
                        }
                        .blur(radius: subscriptionVM.isPremium ? 0 : 4)
                        .padding(.bottom, 100)
                    }
                }

                // MARK: - Paywall Lock Overlay
                if !subscriptionVM.isPremium {
                    VStack {
                        Spacer()
                        VStack(spacing: 12) {
                            HStack {
                                Image(systemName: "lock.fill")
                                    .foregroundStyle(.purple)
                                Text("LOCKED Global Arena")
                                    .font(.headline.weight(.bold))
                            }

                            Text("Climb ranks, unlock new leagues, and challenge global habit tracking bots.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)

                            Button {
                                subscriptionVM.isShowingPaywall = true
                            } label: {
                                Text("Unlock Ranks & Leagues")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 12)
                                    .background(LinearGradient(colors: [.purple, .orange], startPoint: .leading, endPoint: .trailing))
                                    .clipShape(RoundedRectangle(cornerRadius: 14))
                            }
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .clipShape(RoundedRectangle(cornerRadius: 20))
                        .padding(.horizontal)
                        .padding(.bottom, 16)
                    }
                }
            }
            .navigationTitle("Global Ranks")
            .onAppear {
                viewModel.updateUserXP(levelManager.totalXP)
            }
        }
    }
}

// MARK: - Podium Subview Component
private struct PodiumHeaderView: View {
    let participants: [LeaderboardParticipant]

    var body: some View {
        HStack(alignment: .bottom, spacing: 12) {
            // Rank 2 (Left)
            PodiumStep(participant: participants[1], rank: 2, height: 75)
            // Rank 1 (Center)
            PodiumStep(participant: participants[0], rank: 1, height: 105, isWinner: true)
            // Rank 3 (Right)
            PodiumStep(participant: participants[2], rank: 3, height: 60)
        }
    }
}

private struct PodiumStep: View {
    let participant: LeaderboardParticipant
    let rank: Int
    let height: CGFloat
    var isWinner: Bool = false

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(participant.league.themeColor.opacity(0.2))
                    .frame(width: 44, height: 44)

                Image(systemName: participant.avatarSystemImage)
                    .foregroundStyle(participant.league.themeColor)

                if isWinner {
                    Image(systemName: "crown.fill")
                        .font(.caption)
                        .foregroundStyle(.yellow)
                        .offset(y: -26)
                }
            }

            Text(participant.name)
                .font(.caption2.weight(.bold))
                .lineLimit(1)

            Text("\(participant.xp) XP")
                .font(.system(size: 11, weight: .black))
                .foregroundStyle(.purple)

            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.secondarySystemGroupedBackground))
                .overlay(
                    Text("#\(rank)")
                        .font(.headline.weight(.black))
                        .foregroundStyle(.secondary.opacity(0.5))
                )
                .frame(height: height)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Helper Extensions
private extension LeagueTier {
    var icon: String {
        switch self {
        case .bronze, .silver, .gold: return "shield.fill"
        case .platinum: return "sparkles"
        case .diamond: return "rhombus.fill"
        case .legend: return "flame.circle.fill"
        }
    }

    var themeColor: Color {
        switch self {
        case .bronze: return .brown
        case .silver: return .gray
        case .gold: return .yellow
        case .platinum: return .cyan
        case .diamond: return .blue
        case .legend: return .purple
        }
    }
}

private extension User {
    var leagueIcon: String { league.icon }
    var leagueThemeColor: Color { league.themeColor }
}
