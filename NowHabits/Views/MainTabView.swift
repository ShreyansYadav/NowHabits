import SwiftUI

struct MainTabView: View {
    @ObservedObject var petVM: PetViewModel
    @ObservedObject var subscriptionVM: SubscriptionViewModel
    @State private var isPaywallPresented = false

    var body: some View {
        TabView {
            Tab("My Habits", systemImage: "sparkles.rectangle.stack") {
                HabitsView(petVM: petVM, subscriptionVM: subscriptionVM, isPaywallPresented: $isPaywallPresented)
            }

            Tab("Leaderboard", systemImage: "trophy.fill") {
                LeaderboardView(subscriptionVM: subscriptionVM)
            }

            Tab("Analytics", systemImage: "graph.2d") {
                AnalyticsView()
            }

            Tab("Settings", systemImage: "gear") {
                SettingsView(subscriptionVM: subscriptionVM)
            }
        }
        .sheet(isPresented: $isPaywallPresented) {
            PaywallView(subscriptionVM: subscriptionVM, isPaywallPresented: $isPaywallPresented)
        }
    }
}
