//
//  AnalyticsView.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 09/07/26.
//

import SwiftUI
import SwiftData
import Charts

struct AnalyticsView: View {
    @Query private var habits: [Habit]
    
    // MARK: - Global Dynamic Metric Logic Calculations
    private var totalCompletions: Int {
        habits.reduce(0) { $0 + $1.completedDays }
    }
    
    private var globalConsistency: Double {
        guard !habits.isEmpty else { return 0.0 }
        let totalProgress = habits.reduce(0.0) { $0 + $1.progress }
        return totalProgress / Double(habits.count)
    }
    
    private var currentGlobalStreak: Int {
        habits.map { $0.currentStreak }.max() ?? 0
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    
                    // MARK: - Hero Overview Card Panel
                    GlassCard {
                        VStack(spacing: 20) {
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Global Consistency")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundStyle(.secondary)
                                    Text("Overall Progress")
                                        .font(.title2.weight(.heavy))
                                }
                                Spacer()
                                
                                Image(systemName: "sparkles")
                                    .font(.title3)
                                    .foregroundStyle(.yellow)
                            }
                            
                            HStack(spacing: 24) {
                                // Dynamic Glowing Progress Ring
                                GlowingRing(progress: globalConsistency, lineWidth: 16)
                                    .frame(width: 130, height: 130)
                                    .padding(.vertical, 8)
                                
                                // Side Stats Row Stack Container
                                VStack(alignment: .leading, spacing: 16) {
                                    MiniStatRow(title: "Total Done", value: "\(totalCompletions)", icon: "checkmark.circle.fill", iconColor: .green)
                                    MiniStatRow(title: "Best Streak", value: "\(currentGlobalStreak) Days", icon: "flame.fill", iconColor: .orange)
                                    MiniStatRow(title: "Active Tracks", value: "\(habits.count)", icon: "target", iconColor: .blue)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // MARK: - Individual Break Down Row Stack
                    VStack(alignment: .leading, spacing: 14) {
                        Text("Individual Breakdown")
                            .font(.system(.title3, design: .rounded, weight: .bold))
                            .padding(.horizontal)
                        
                        if habits.isEmpty {
                            ContentUnavailableView {
                                Label("No Analytics Tracked", systemImage: "chart.bar.xaxis")
                            } description: {
                                Text("Create and complete a few habits to look over your progress data.")
                            }
                            .padding(.top, 40)
                        } else {
                            LazyVStack(spacing: 12) {
                                ForEach(habits) { habit in
                                    NavigationLink(destination: HabitDetailedAnalyticsView(habit: habit)) {
                                        SparklineHabitRow(habit: habit)
                                            .padding()
                                            .background(.ultraThinMaterial)
                                            .cornerRadius(16)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 16)
                                                    .stroke(Color.white.opacity(0.1), lineWidth: 0.5)
                                            )
                                    }
                                    .buttonStyle(ScaleButtonStyle())
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
            .navigationTitle("Analytics")
            .background(
                ZStack {
                    Color(.systemBackground)
                    
                    Circle()
                        .fill(Color.indigo.opacity(0.12))
                        .frame(width: 400, height: 400)
                        .blur(radius: 80)
                        .offset(x: -150, y: -200)
                }
                .ignoresSafeArea()
            )
        }
    }
}

// MARK: - Integrated Reusable Display Blocks

struct GlassCard<Content: View>: View {
    let content: Content
    
    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }
    
    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .padding(20)
        .background(.ultraThinMaterial)
        .cornerRadius(24)
        .overlay(
            RoundedRectangle(cornerRadius: 24)
                .stroke(
                    LinearGradient(
                        colors: [.white.opacity(0.18), .clear, .white.opacity(0.06)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: Color.black.opacity(0.04), radius: 12, x: 0, y: 6)
    }
}

struct SparklineHabitRow: View {
    @Bindable var habit: Habit
    
    private var sparklinePoints: [(date: Date, count: Int)] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<7).map { dayOffset in
            let targetDay = calendar.date(byAdding: .day, value: -dayOffset, to: today)!
            let dailyCount = habit.completionHistory.filter { calendar.isDate($0, inSameDayAs: targetDay) }.count
            return (date: targetDay, count: dailyCount)
        }.reversed()
    }
    
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: habit.sfSymbolName)
                .font(.title3)
                .foregroundStyle(habit.tintColor)
                .frame(width: 40, height: 40)
                .background(habit.tintColor.opacity(0.14))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(habit.habitName)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(habit.currentStreak == 1 ? "1 day streak" : "\(habit.currentStreak) days streak")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            if !habit.completionHistory.isEmpty {
                Chart(sparklinePoints, id: \.date) { point in
                    LineMark(
                        x: .value("Day", point.date),
                        y: .value("Count", point.count)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(habit.tintColor)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round))
                    
                    AreaMark(
                        x: .value("Day", point.date),
                        y: .value("Count", point.count)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(LinearGradient(colors: [habit.tintColor.opacity(0.15), .clear], startPoint: .top, endPoint: .bottom))
                }
                .chartXAxis(.hidden)
                .chartYAxis(.hidden)
                .frame(width: 75, height: 32)
                .padding(.horizontal, 4)
            } else {
                Text("---")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(width: 75, height: 32)
            }
            
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color(.tertiaryLabel))
        }
    }
}

struct MiniStatRow: View {
    let title: String
    let value: String
    let icon: String
    let iconColor: Color
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(iconColor)
                .frame(width: 28, height: 28)
                .background(iconColor.opacity(0.12))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 0) {
                Text(value)
                    .font(.subheadline.weight(.bold))
                Text(title)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }
}

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.97 : 1.0)
            .opacity(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.25, dampingFraction: 0.6), value: configuration.isPressed)
    }
}
// MARK: - Previews
#Preview {
    AnalyticsView()
        .modelContainer(for: Habit.self, inMemory: true)
}
