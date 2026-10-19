//  HabitsView.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 09/07/26.
//

import SwiftUI
import SwiftData
import StoreKit

struct HabitsView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Habit.habitStartedAt, order: .reverse) private var habits: [Habit]
    
    // StoreKit 2 State Manager
    @State private var storeManager = StoreKitManager.shared
    @State private var trialManager = TrialAccessManager.shared
    @State private var showingPaywallSheet = false
    @State private var showingAddHabitSheet = false

    // MARK: - Arc Celebration Popup States
    @State private var showArcPopup = false
    @State private var activeCount = 0
    @State private var activeHabitName = ""

    var body: some View {
        ZStack {
            // MARK: - Main Content Layer
            NavigationStack {
                ScrollView {
                    VStack(spacing: 20) {
                        // Header Dashboard
                        DashboardHeaderView(
                            totalCount: habits.count,
                            completedCount: habits.filter(\.isCompletedToday).count
                        ) {
                            // 🔒 Habit Limit Check (Max 5 Habits for Free Users)
                            if habits.count >= 5 && !trialManager.hasAccess(isPremium: storeManager.isPremium) {
                                showingPaywallSheet = true
                            } else {
                                showingAddHabitSheet = true
                            }
                        }

                        if habits.isEmpty {
                            ContentUnavailableView {
                                Label("No Habits Tracked", systemImage: "plus.circle.fill")
                            } description: {
                                Text("Tap the button above to begin building your habits.")
                            }
                            .padding(.top, 60)
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(habits) { habit in
                                    NavigationLink {
                                        HabitDetailView(habit: habit)
                                    } label: {
                                        InteractiveHabitCard(habit: habit, onToggle: {
                                            toggleHabitCompletion(habit)
                                        })
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                    .padding(.bottom, 110)
                    .padding(.vertical)
                }
                .navigationTitle("Today's Habits")
                .navigationBarHidden(true)
                .background(
                    ZStack {
                        Color(.systemBackground)
                        Circle()
                            .fill(Color.purple.opacity(0.06))
                            .frame(width: 350, height: 350)
                            .blur(radius: 70)
                            .offset(x: 180, y: -150)
                    }
                    .ignoresSafeArea()
                )
            }
            .onAppear {
                verifyDailyRolloverResets()
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    verifyDailyRolloverResets()
                }
            }
            .sheet(isPresented: $showingAddHabitSheet) {
                AddEditHabitView()
            }
            .sheet(isPresented: $showingPaywallSheet) {
                PaywallView(storeKit: storeManager)
            }

            // MARK: - Full Screen Animated Celebration Popup
            if showArcPopup {
                ArcHabitPopupView(
                    isPresented: $showArcPopup,
                    habitName: activeHabitName,
                    streakCount: activeCount
                )
                .zIndex(100)
            }
        }
    }

    private func verifyDailyRolloverResets() {
        for habit in habits {
            habit.autoResetDailyStatus()
        }
        try? modelContext.save()
    }

    private func toggleHabitCompletion(_ habit: Habit) {
        let impactFeedback = UIImpactFeedbackGenerator(style: .medium)
        impactFeedback.impactOccurred()

        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            habit.isCompletedToday.toggle()

            if habit.isCompletedToday {
                habit.completedDays += 1
                habit.completionHistory.append(Date())
                
                activeHabitName = habit.habitName
                activeCount = habit.completedDays
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    showArcPopup = true
                }
            } else {
                habit.completedDays = max(0, habit.completedDays - 1)
                let calendar = Calendar.current
                let today = calendar.startOfDay(for: Date())
                habit.completionHistory.removeAll { calendar.isDate($0, inSameDayAs: today) }
            }

            let baseRequiredDays: Double = habit.habitFrequency == .daily ? 21.0 : (habit.habitFrequency == .weekly ? 4.0 : 1.0)
            habit.progress = min(1.0, Double(habit.completedDays) / baseRequiredDays)

            try? modelContext.save()
        }
    }
}

// MARK: - Dashboard Header View
struct DashboardHeaderView: View {
    let totalCount: Int
    let completedCount: Int
    let onAddTap: () -> Void
    
    var body: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Text(Date().formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("NowHabits")
                        .font(.system(size: 34, weight: .black, design: .rounded))
                    
                    Circle()
                        .fill(Color.purple)
                        .frame(width: 7, height: 7)
                }
                
                if totalCount > 0 {
                    Text("\(completedCount) of \(totalCount) completed today")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                }
            }
            
            Spacer()
            
            Button(action: onAddTap) {
                Image(systemName: "plus")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(14)
                    .background(Circle().fill(Color.purple.gradient))
                    .shadow(color: Color.purple.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(.horizontal)
        .padding(.top, 10)
    }
}

// MARK: - Interactive Habit Card
struct InteractiveHabitCard: View {
    @Bindable var habit: Habit
    let onToggle: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            Button(action: onToggle) {
                ZStack {
                    Circle()
                        .stroke(habit.isCompletedToday ? Color.green : Color.primary.opacity(0.15), lineWidth: 2.5)
                        .frame(width: 28, height: 28)
                    
                    if habit.isCompletedToday {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 18, height: 18)
                            .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 4) {
                ZStack(alignment: .leading) {
                    Text(habit.habitName)
                        .font(.headline.weight(.semibold))
                        .foregroundStyle(habit.isCompletedToday ? .secondary : .primary)
                        .lineLimit(1)
                    
                    if habit.isCompletedToday {
                        ScribbleLineShape()
                            .stroke(Color.black.opacity(0.85), lineWidth: 2)
                            .frame(height: 8)
                    }
                }
                
                HStack(spacing: 6) {
                    Label("\(habit.completedDays) Days", systemImage: "flame.fill")
                        .foregroundStyle(habit.completedDays > 0 ? .orange : .secondary)
                    
                    Text("•")
                        .foregroundStyle(.tertiary)
                    
                    Text(habit.category.rawValue.capitalized)
                        .foregroundStyle(.secondary)
                }
                .font(.caption)
            }
            
            Spacer()
            
            ContributionGridMatrix(completionHistory: habit.completionHistory, tintColor: habit.tintColor)
                .frame(width: 76, height: 50)
            
            Image(systemName: habit.sfSymbolName)
                .font(.title3)
                .foregroundStyle(habit.isCompletedToday ? .secondary : habit.tintColor)
                .frame(width: 42, height: 42)
                .background(habit.isCompletedToday ? Color.primary.opacity(0.04) : habit.tintColor.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20))
        .cornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.primary.opacity(0.06), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.02), radius: 6, x: 0, y: 3)
    }
}

// MARK: - Subcomponent: 5-Week Contribution Grid Generator
struct ContributionGridMatrix: View {
    let completionHistory: [Date]
    let tintColor: Color
    
    private var columns: [GridItem] {
        Array(repeating: GridItem(.fixed(8), spacing: 3), count: 7)
    }
    
    private var gridDays: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        let currentWeekday = calendar.component(.weekday, from: today)
        let totalBlocks = 28
        
        return (0..<totalBlocks).map { index in
            let dayOffset = index - (totalBlocks - currentWeekday)
            return calendar.date(byAdding: .day, value: dayOffset, to: today) ?? today
        }
    }
    
    var body: some View {
        LazyVGrid(columns: columns, spacing: 4) {
            ForEach(gridDays, id: \.self) { dayDate in
                let wasCompletedOnDay = completionHistory.contains { dateInHistory in
                    Calendar.current.isDate(dateInHistory, inSameDayAs: dayDate)
                }
                
                RoundedRectangle(cornerRadius: 2)
                    .fill(wasCompletedOnDay ? tintColor : Color.primary.opacity(0.06))
                    .frame(width: 8, height: 8)
            }
        }
        .frame(width: 74, height: 44)
    }
}

// MARK: - Helper Button Style
struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

#Preview {
    HabitsView()
        .modelContainer(for: Habit.self, inMemory: true)
}
