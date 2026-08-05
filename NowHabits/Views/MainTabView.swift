import SwiftUI

struct MainTabView: View {
    @ObservedObject var petVM: PetViewModel
    @ObservedObject var subscriptionVM: SubscriptionViewModel
    @State private var isPaywallPresented = false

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
                SettingsView(subscriptionVM: subscriptionVM)
            }
        }
        .sheet(isPresented: $isPaywallPresented) {
            PaywallView()
        }
    }
}
