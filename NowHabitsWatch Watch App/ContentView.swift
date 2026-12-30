//  ContentView.swift (watchOS)
//  NowHabitsWatch

import SwiftUI
import SwiftData
import WatchKit

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Habit.habitStartedAt, order: .reverse) private var habits: [Habit]
    
    // Persistent flag for Watch Onboarding state
    @AppStorage("hasCompletedWatchOnboarding") private var hasCompletedWatchOnboarding = false
    @State private var onboardingTab = 0

    var body: some View {
        ZStack {
            // Background Ambient Ambient Glow
            ZStack {
                Color.black.ignoresSafeArea()
                Circle()
                    .fill(Color.purple.opacity(0.2))
                    .frame(width: 140, height: 140)
                    .blur(radius: 35)
                    .offset(x: 30, y: -40)
            }
            .ignoresSafeArea()

            if !hasCompletedWatchOnboarding {
                // MARK: - WATCH ONBOARDING FLOW
                TabView(selection: $onboardingTab) {
                    // Page 1: Welcome
                    VStack(spacing: 10) {
                        Image(systemName: "hand.wave.fill")
                            .font(.system(size: 32))
                            .foregroundStyle(.purple.gradient)
                        
                        Text("Welcome to\nNowHabits")
                            .font(.system(size: 15, weight: .bold, design: .rounded))
                            .multilineTextAlignment(.center)
                        
                        Text("Swipe to continue")
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                    }
                    .tag(0)

                    // Page 2: Auto Sync & Pairing
                    VStack(spacing: 8) {
                        Image(systemName: "iphone.and.arrow.forward")
                            .font(.system(size: 28))
                            .foregroundStyle(.purple.gradient)
                        
                        Text("Synced with iPhone")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                        
                        Text("Your iOS habits and streaks appear here automatically.")
                            .font(.system(size: 10))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .tag(1)

                    // Page 3: Finish & Pair
                    VStack(spacing: 10) {
                        Image(systemName: "checkmark.seal.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(.green.gradient)
                        
                        Text("Ready to Build!")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                        
                        Button("Get Started") {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                hasCompletedWatchOnboarding = true
                            }
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.purple)
                        .font(.system(size: 12, weight: .bold))
                    }
                    .tag(2)
                }
                .tabViewStyle(.page)
                .transition(.opacity)

            } else {
                // MARK: - MAIN HABITS LIST
                NavigationStack {
                    ScrollView {
                        VStack(spacing: 10) {
                            // Header
                            HStack(spacing: 4) {
                                Text("NowHabits")
                                    .font(.system(size: 18, weight: .black, design: .rounded))
                                Circle()
                                    .fill(Color.purple)
                                    .frame(width: 5, height: 5)
                                Spacer()
                            }
                            .padding(.horizontal, 4)

                            if habits.isEmpty {
                                // Empty State
                                VStack(spacing: 8) {
                                    Image(systemName: "sparkles")
                                        .font(.title2)
                                        .foregroundStyle(.purple)
                                    Text("No Habits Today")
                                        .font(.system(size: 13, weight: .bold))
                                    Text("Add habits on iPhone.")
                                        .font(.system(size: 10))
                                        .foregroundStyle(.secondary)
                                }
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 16))
                            } else {
                                // Habits List
                                LazyVStack(spacing: 8) {
                                    ForEach(habits) { habit in
                                        WatchHabitCard(habit: habit) {
                                            toggleHabit(habit)
                                        }
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 6)
                    }
                }
                .transition(.opacity)
            }
        }
    }

    private func toggleHabit(_ habit: Habit) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            habit.isCompletedToday.toggle()
            let calendar = Calendar.current
            let today = calendar.startOfDay(for: Date())

            if habit.isCompletedToday {
                habit.completedDays += 1
                habit.completionHistory.append(Date())
                WKInterfaceDevice.current().play(.success)
            } else {
                habit.completedDays = max(0, habit.completedDays - 1)
                habit.completionHistory.removeAll { calendar.isDate($0, inSameDayAs: today) }
                WKInterfaceDevice.current().play(.click)
            }
            
            try? modelContext.save()
        }
    }
}

// MARK: - Habit Card Subview
struct WatchHabitCard: View {
    @Bindable var habit: Habit
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 10) {
                ZStack {
                    Circle()
                        .stroke(habit.isCompletedToday ? Color.green : Color.white.opacity(0.25), lineWidth: 2)
                        .frame(width: 22, height: 22)

                    if habit.isCompletedToday {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 14, height: 14)
                    }
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.habitName)
                        .font(.system(size: 13, weight: .bold, design: .rounded))
                        .foregroundStyle(habit.isCompletedToday ? .secondary : .primary)
                        .strikethrough(habit.isCompletedToday)
                        .lineLimit(1)

                    HStack(spacing: 4) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 9))
                            .foregroundStyle(habit.currentStreak > 0 ? .orange : .secondary)
                        Text("\(habit.currentStreak) Days")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(.secondary)
                    }
                }

                Spacer()

                Image(systemName: habit.sfSymbolName.isEmpty ? "star.fill" : habit.sfSymbolName)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(habit.isCompletedToday ? .secondary : habit.tintColor)
                    .frame(width: 26, height: 26)
                    .background(habit.isCompletedToday ? Color.white.opacity(0.08) : habit.tintColor.opacity(0.2))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .padding(10)
            .background(Color.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
        }
        .buttonStyle(.plain)
    }
}  
