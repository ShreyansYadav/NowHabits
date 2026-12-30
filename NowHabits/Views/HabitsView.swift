//
//  HabitsView.swift
//  NowHabits
//

import SwiftUI
import SwiftData
import StoreKit

struct HabitsView: View {
    
    @AppStorage("enable_haptics") private var enableHaptics: Bool = true
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: \Habit.habitStartedAt, order: .reverse) private var habits: [Habit]
    
    @State private var storeManager = StoreKitManager.shared
    @State private var themeManager = ThemeManager.shared
    @State private var showingPaywallSheet = false
    @State private var showingAddHabitSheet = false
    

    // Arc Celebration Popup States
    @State private var showArcPopup = false
    @State private var activeCount = 0
    @State private var activeHabitName = ""
    @State private var toggleFeedback = false

    private var activeAccent: Color {
        themeManager.activePrimaryAccent(for: storeManager.effectiveTier)
    }

    var body: some View {
        ZStack {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 20) {
                        DashboardHeaderView(
                            totalCount: habits.count,
                            completedCount: habits.filter(\.isCompletedToday).count,
                            accentColor: activeAccent,
                            tierBadge: storeManager.effectiveTier == .free ? nil : storeManager.effectiveTier.displayName.uppercased()
                        ) {
                            let maxAllowed = storeManager.effectiveTier.maxHabits
                            if habits.count >= maxAllowed {
                                showingPaywallSheet = true
                            } else {
                                showingAddHabitSheet = true
                            }
                        }
                        
                        MomentumCardView(
                            
                            level: UserLevelManager.shared.currentLevel,
                            currentXP: UserLevelManager.shared.totalXP,
                            nextLevelXP: UserLevelManager.shared.xpForNextLevel,
                            progress: UserLevelManager.shared.levelProgress,
                            streak: habits.map(\.currentStreak).max() ?? 0
                        )

                        if habits.isEmpty {
                            ContentUnavailableView {
                                Label("No Habits Tracked", systemImage: "plus.circle.fill")
                            } description: {
                                Text("Tap the + button above to begin building your habits.")
                            }
                            .padding(.top, 60)
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(habits) { habit in
                                    NavigationLink {
                                        HabitDetailView(habit: habit)
                                    } label: {
                                        InteractiveHabitCard(
                                            habit: habit,
                                            canShowCustomBanner: storeManager.effectiveTier.canUseCustomBanners,
                                            onToggle: { toggleHabitCompletion(habit) }
                                        )
                                    }
                                    .buttonStyle(.plain)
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
                            .fill(activeAccent.opacity(0.08))
                            .frame(width: 350, height: 350)
                            .blur(radius: 70)
                            .offset(x: 180, y: -150)
                    }
                    .ignoresSafeArea()
                )
            }
            .sensoryFeedback(.impact(weight: .medium), trigger: toggleFeedback) { _, _ in
                enableHaptics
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
        let xpPoints = Int((25.0 * storeManager.effectiveTier.xpMultiplier).rounded())

        toggleFeedback.toggle()

        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            habit.isCompletedToday.toggle()

            if habit.isCompletedToday {
                habit.completedDays += 1
                habit.completionHistory.append(Date())
                UserLevelManager.shared.addXP(xpPoints)

                
                activeHabitName = habit.habitName
                activeCount = habit.currentStreak
                
                Task {
                    try? await Task.sleep(for: .milliseconds(100))
                    showArcPopup = true
                }
            } else {
                habit.completedDays = max(0, habit.completedDays - 1)
                let calendar = Calendar.current
                let today = calendar.startOfDay(for: Date())
                habit.completionHistory.removeAll { calendar.isDate($0, inSameDayAs: today) }
                UserLevelManager.shared.removeXP(xpPoints)

            }

            let baseRequiredDays: Double = habit.habitFrequency == .daily ? 21.0 : (habit.habitFrequency == .weekly ? 4.0 : 1.0)
            habit.progress = min(1.0, Double(habit.completedDays) / baseRequiredDays)

            try? modelContext.save()
        }
    }
}

struct DashboardHeaderView: View {
    let totalCount: Int
    let completedCount: Int
    let accentColor: Color
    let tierBadge: String?
    let onAddTap: () -> Void
    
    var body: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 4) {
                Text(Date().formatted(.dateTime.weekday(.wide).month(.abbreviated).day()))
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                
                HStack(alignment: .center, spacing: 8) {
                    Text("NowHabits")
                        .font(.system(size: 34, weight: .black, design: .rounded))
                    
                    Circle()
                        .fill(accentColor)
                        .frame(width: 7, height: 7)
                    
                    if let tierBadge {
                        Text(tierBadge)
                            .font(.system(size: 10, weight: .black))
                            .padding(.horizontal, 8)
                            .padding(.vertical, 3)
                            .background(accentColor.opacity(0.16), in: Capsule())
                            .foregroundStyle(accentColor)
                    }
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
                    .background(Circle().fill(accentColor.gradient))
                    .shadow(color: accentColor.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(.horizontal)
        .padding(.top, 10)
    }
}

struct MomentumCardView: View {
    let level: Int
    let currentXP: Int
    let nextLevelXP: Int
    let progress: Double
    let streak: Int
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Your momentum")
                        .font(.subheadline)
                        .foregroundStyle(Color.white.opacity(0.65))
                    Text("Level \(level)")
                        .font(.system(.title, design: .rounded, weight: .bold))
                        .foregroundStyle(.white)
                }
                
                Spacer()
                
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                    Text("\(streak) Day Streak")
                }
                .font(.caption.weight(.bold))
                .foregroundStyle(Color(red: 232/255, green: 122/255, blue: 62/255))
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(red: 58/255, green: 42/255, blue: 32/255), in: Capsule())
            }
        
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.12))
                    Capsule()
                        .fill(Color(red: 232/255, green: 122/255, blue: 62/255))
                        .frame(width: geo.size.width * min(max(progress, 0), 1))
                }
            }
            .frame(height: 10)
            
            HStack {
                Text("\(currentXP) XP")
                Spacer()
                Text("\(nextLevelXP) XP")
            }
            .font(.caption.weight(.medium))
            .foregroundStyle(Color.white.opacity(0.65))

        }
        .padding(20)
        .background(Color(red: 34/255, green: 30/255, blue: 26/255), in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .padding(.horizontal)
    }
}

struct InteractiveHabitCard: View {
    @Bindable var habit: Habit
    let canShowCustomBanner: Bool
    let onToggle: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if canShowCustomBanner, habit.hasCustomBanner {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles")
                        .font(.caption2.weight(.bold))
                    Text(habit.bannerText.isEmpty ? "EXCLUSIVE HABIT" : habit.bannerText.uppercased())
                        .font(.system(size: 10, weight: .black, design: .rounded))
                        .kerning(1.1)
                    Spacer()
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    LinearGradient(
                        colors: [habit.bannerColor ?? habit.tintColor, (habit.bannerColor ?? habit.tintColor).opacity(0.65)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )
            }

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
                                .stroke(Color.primary.opacity(0.75), lineWidth: 2)
                                .frame(height: 8)
                        }
                    }
                    
                    HStack(spacing: 6) {
                        Label("\(habit.currentStreak) Days", systemImage: "flame.fill")
                            .foregroundStyle(habit.currentStreak > 0 ? .orange : .secondary)
                        
                        Text("•").foregroundStyle(.tertiary)
                        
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
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(
                    canShowCustomBanner && habit.hasCustomBanner
                        ? (habit.bannerColor ?? habit.tintColor).opacity(0.45)
                        : Color.primary.opacity(0.06),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.03), radius: 6, x: 0, y: 3)
    }
}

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

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1.0)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}
