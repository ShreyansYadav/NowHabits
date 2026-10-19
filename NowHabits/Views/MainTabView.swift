//  MainTabView.swift
//  NowHabits

import SwiftUI

struct MainTabView: View {
    @State private var isPaywallPresented = false
    @State private var storeManager = StoreKitManager.shared

    var body: some View {
        TabView {
            Tab("My Habits", systemImage: "sparkles.rectangle.stack") {
                HabitsView()
            }

            Tab("Leaderboard", systemImage: "trophy.fill") {
                LeaderboardView()
            }

            Tab("Analytics", systemImage: "graph.2d") {
                AnalyticsView()
            }

            Tab("Settings", systemImage: "gear") {
                SettingsView()
            }
        }
        .sheet(isPresented: $isPaywallPresented) {
            PaywallView(storeKit: storeManager)
        }
    }
}

#Preview {
    MainTabView()
}
