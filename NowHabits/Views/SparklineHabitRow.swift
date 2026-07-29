//
//  SparklineHabitRow.swift
//  NowHabits
//
//  Created by Shreyans Yadav on [Current Date].
//

import SwiftUI
import Charts // Crucial for Swift Charts

struct SparklineHabitRow: View {
    @Bindable var habit: Habit
    
    // MARK: - Sparkline Data Concept
    // In a real implementation, you would generate points based on recent history.
    // We can use the completion timestamps to draw recent consistency (simple count over days).
    private var sparklinePoints: [(date: Date, count: Int)] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        // Generate the last 7 days of data points (simple count per day)
        return (0..<7).map { dayOffset in
            let targetDay = calendar.date(byAdding: .day, value: -dayOffset, to: today)!
            // Count completions on that specific day
            let dailyCount = habit.completionHistory.filter { calendar.isDate($0, inSameDayAs: targetDay) }.count
            return (date: targetDay, count: dailyCount)
        }.reversed() // Put them in chronological order
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Left: Habit Icon & Unique Color
            Image(systemName: habit.sfSymbolName)
                .foregroundStyle(habit.tintColor)
                .font(.title3.weight(.medium))
                .frame(width: 36, height: 36)
                .background(habit.tintColor.opacity(0.15))
                .cornerRadius(10)
            
            // Middle: Core Meta Info
            VStack(alignment: .leading, spacing: 2) {
                Text(habit.habitName)
                    .font(.headline.weight(.semibold))
                Text("\(habit.progress.formatted(.percent.precision(.fractionLength(0)))) consistency")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            // Right: Condensed Sparkline Chart (Modern UX detail)
            if !habit.completionHistory.isEmpty {
                Chart(sparklinePoints, id: \.date) { point in
                    // Linear line (The actual data pattern)
                    LineMark(
                        x: .value("Date", point.date),
                        y: .value("Count", point.count)
                    )
                    .interpolationMethod(.catmullRom) // Smooth curves look premium
                    .foregroundStyle(habit.tintColor)
                    
                    // Area (Matching the visualization style in image_4.png)
                    AreaMark(
                        x: .value("Date", point.date),
                        y: .value("Count", point.count)
                    )
                    .interpolationMethod(.catmullRom)
                    .foregroundStyle(habit.tintColor.opacity(0.1).gradient) // Subtle gradient fill
                }
                .chartYAxis(.hidden) // Minimize clutter in list row
                .chartXAxis(.hidden)
                .frame(width: 80, height: 36)
                .padding(.horizontal, 4)
            } else {
                // Fallback for new habits
                Text("---")
                    .foregroundStyle(.secondary)
                    .frame(width: 80, height: 36)
            }
            
            // Interaction affordance ( chevron )
            Image(systemName: "chevron.right")
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color(.tertiaryLabel))
        }
        .padding(.vertical, 8)
    }
}
