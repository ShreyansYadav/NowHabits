//
//  LeaderboardView.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 28/07/2026.
//

import SwiftUI

struct LeaderboardView: View {
    @ObservedObject var subscriptionVM: SubscriptionViewModel
    @State private var levelManager = UserLevelManager()
    
    private let rankTiers = [
        ("1", "Jordan P.", "LOCKED Legend", "1,240 XP", "flame.circle.fill", Color.purple),
        ("2", "Marcus V.", "Diamond V", "980 XP", "rhombus.fill", Color.blue),
        ("3", "Elena R.", "Platinum IV", "750 XP", "sparkles", Color.cyan),
        ("4", "You", "Bronze I", "180 XP", "shield.fill", Color.brown),
        ("5", "Devon S.", "Bronze I", "140 XP", "shield.fill", Color.brown)
    ]
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(.systemGroupedBackground)
                    .ignoresSafeArea()
                
                VStack(spacing: 16) {
                    // Header Status Bar (Level & XP Progress)
                    VStack(spacing: 10) {
                        HStack {
                            HStack(spacing: 6) {
                                Image(systemName: levelManager.currentRank.icon)
                                    .foregroundStyle(levelManager.currentRank.badgeColor)
                                Text(levelManager.currentRank.rawValue)
                                    .font(.subheadline.weight(.bold))
                            }
                            
                            Spacer()
                            
                            Text("Level \(levelManager.currentLevel)")
                                .font(.headline.weight(.black))
                                .foregroundStyle(.purple)
                        }
                        
                        // LOCKED Progress Bar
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
                    
                    // Global League List
                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(rankTiers, id: \.0) { position, name, tier, xp, icon, color in
                                HStack(spacing: 14) {
                                    Text(position)
                                        .font(.headline.weight(.black))
                                        .foregroundStyle(position == "1" ? .orange : .secondary)
                                        .frame(width: 24)
                                    
                                    Image(systemName: icon)
                                        .foregroundStyle(color)
                                        .font(.title3)
                                    
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(name)
                                            .font(.subheadline.weight(.bold))
                                        Text(tier)
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                    
                                    Spacer()
                                    
                                    Text(xp)
                                        .font(.subheadline.weight(.black))
                                        .foregroundStyle(.purple)
                                }
                                .padding()
                                .background(name == "You" ? Color.purple.opacity(0.1) : Color(.secondarySystemGroupedBackground))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 16)
                                        .stroke(name == "You" ? Color.purple : Color.clear, lineWidth: 1.5)
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                            }
                        }
                        .padding(.horizontal)
                        .blur(radius: subscriptionVM.isPremium ? 0 : 4)
                    }
                    
                    // LOCKED League Paywall overlay
                    if !subscriptionVM.isPremium {
                        VStack(spacing: 14) {
                            HStack {
                                Image(systemName: "lock.fill")
                                    .foregroundStyle(.purple)
                                Text("LOCKED Global Arena")
                                    .font(.headline.weight(.bold))
                            }
                            
                            Text("Climb ranks, level up your profile, and complete daily XP challenges.")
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
                        .padding(.bottom, 8)
                    }
                }
            }
            .navigationTitle("Global Ranks")
        }
    }
}
