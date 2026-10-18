import SwiftUI
import SwiftData
import Charts

struct HabitDetailedAnalyticsView: View {
    @Bindable var habit: Habit
    @State private var selectedHourFilter: Double = 12.0
    
    // MARK: - Cache for heavy calculations when needed
    @State private var heavyFilteredCompletionsCount: Int? = nil
    
    // MARK: - Computed Real Data Metrics
    
    // 1. Filters the exact timestamps to only show completions within +/- 2 hours of the slider
    // Uses cached value if available to avoid heavy main thread computation for large datasets.
    private var filteredCompletionsCount: Int {
        if let cached = heavyFilteredCompletionsCount {
            return cached
        }
        
        return habit.completionHistory.filter { date in
            let hour = hourFraction(from: date)
            let difference = abs(hour - selectedHourFilter)
            // Checks within 2 hours, and handles midnight wrap-around (e.g. 23:00 to 01:00)
            return difference <= 2.0 || difference >= 22.0
        }.count
    }
    
    private var completionRate: Double {
        let daysSinceStart = Calendar.current.dateComponents([.day], from: habit.habitStartedAt, to: Date()).day ?? 1
        let safeDays = max(1, daysSinceStart)
        return min(1.0, Double(habit.completedDays) / Double(safeDays))
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                
                // MARK: - Hero Header
                VStack(spacing: 12) {
                    Image(systemName: habit.sfSymbolName)
                        .font(.system(size: 56, weight: .semibold))
                        .foregroundStyle(habit.tintColor)
                        .frame(width: 100, height: 100)
                        .background(
                            Circle()
                                .fill(habit.tintColor.opacity(0.15))
                                .shadow(color: habit.tintColor.opacity(0.3), radius: 15, x: 0, y: 8)
                        )
                    
                    VStack(spacing: 4) {
                        Text(habit.habitName)
                            .font(.largeTitle.weight(.heavy))
                        
                        Text("Started \(habit.habitStartedAt.formatted(date: .abbreviated, time: .omitted))")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.top, 10)
                
                // MARK: - Core Insights Grid
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    InsightCard(
                        title: "Completion Rate",
                        value: completionRate.formatted(.percent.precision(.fractionLength(0))),
                        icon: "chart.pie.fill",
                        color: .blue
                    )
                    InsightCard(
                        title: "Total Logged",
                        value: "\(habit.completedDays)",
                        icon: "checkmark.seal.fill",
                        color: .green
                    )
                }
                
                // MARK: - Time Consistency Line Chart
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Completion Time Trend")
                            .font(.headline)
                        Text("When do you usually complete this task?")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    if habit.completionHistory.isEmpty {
                        ContentUnavailableView("No Data Yet", systemImage: "clock.badge.exclamationmark", description: Text("Complete this habit to generate your time trend."))
                            .frame(height: 180)
                    } else {
                        Chart {
                            // Offloading any potential heavy sorting and looping to main thread since Chart needs it directly
                            ForEach(habit.completionHistory.sorted(), id: \.self) { date in
                                LineMark(
                                    x: .value("Date", date, unit: .day),
                                    y: .value("Time", hourFraction(from: date))
                                )
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(
                                    LinearGradient(colors: [habit.tintColor, habit.tintColor.opacity(0.3)], startPoint: .top, endPoint: .bottom)
                                )
                                .lineStyle(StrokeStyle(lineWidth: 3, lineCap: .round))
                                
                                PointMark(
                                    x: .value("Date", date, unit: .day),
                                    y: .value("Time", hourFraction(from: date))
                                )
                                .foregroundStyle(habit.tintColor)
                                .symbolSize(60)
                            }
                        }
                        .chartYScale(domain: 0...24)
                        .chartYAxis {
                            AxisMarks(values: [0, 6, 12, 18, 24]) { value in
                                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [4]))
                                AxisValueLabel {
                                    if let hour = value.as(Int.self) {
                                        Text("\(hour):00")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                        .frame(height: 220)
                    }
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(20)
                
                // MARK: - Time-Filtered Heatmap
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Time-Filtered Contribution")
                            .font(.headline)
                        Text("Discover how often you succeed at different times of day.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    
                    HStack {
                        Text("Around \(Int(selectedHourFilter)):00")
                            .font(.title2.weight(.bold))
                            .foregroundStyle(habit.tintColor)
                        Spacer()
                    }
                    
                    Slider(value: $selectedHourFilter, in: 0...24, step: 1)
                        .tint(habit.tintColor)
                    
                    Text("Showing \(filteredCompletionsCount) completions roughly 2 hours before/after \(Int(selectedHourFilter)):00.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    
                    // The Grid now dynamically updates based on the slider!
                    ContributionGrid(
                        completedDays: filteredCompletionsCount,
                        habitName: habit.habitName,
                        activeColor: habit.tintColor
                    )
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(16)
                    .shadow(color: Color.black.opacity(0.03), radius: 5, x: 0, y: 2)
                }
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(20)
            }
            .padding(.horizontal)
            .padding(.bottom, 40)
        }
        .navigationTitle("Insights")
        .navigationBarTitleDisplayMode(.inline)
        
        // MARK: - Efficiency Improvement:
        // Offload heavy filtering/calculations for large datasets to background thread on appear.
        // Clear cached heavy data on disappear to free up memory.
        .onAppear {
            // Only offload heavy work if large dataset detected.
            guard habit.completionHistory.count > 1000 else {
                heavyFilteredCompletionsCount = nil
                return
            }
            
            // Perform heavy filtering asynchronously to avoid blocking main thread UI.
            Task {
                let count = habit.completionHistory.filter { date in
                    let hour = hourFraction(from: date)
                    let difference = abs(hour - selectedHourFilter)
                    return difference <= 2.0 || difference >= 22.0
                }.count
                // Update on main thread
                await MainActor.run {
                    heavyFilteredCompletionsCount = count
                }
            }
        }
        .onDisappear {
            // Clear cached data to free memory when view disappears
            heavyFilteredCompletionsCount = nil
        }
        // Update cached filtered count when the selectedHourFilter changes and data is large
        // This ensures cache stays relevant without blocking main thread
        .onChange(of: selectedHourFilter) { newValue in
            guard habit.completionHistory.count > 1000 else {
                heavyFilteredCompletionsCount = nil
                return
            }
            Task {
                let count = habit.completionHistory.filter { date in
                    let hour = hourFraction(from: date)
                    let difference = abs(hour - newValue)
                    return difference <= 2.0 || difference >= 22.0
                }.count
                await MainActor.run {
                    heavyFilteredCompletionsCount = count
                }
            }
        }
    }
    
    // Helper to get exact hour as a decimal (e.g., 1:30 PM = 13.5)
    private func hourFraction(from date: Date) -> Double {
        let components = Calendar.current.dateComponents([.hour, .minute], from: date)
        let hour = Double(components.hour ?? 0)
        let minute = Double(components.minute ?? 0) / 60.0
        return hour + minute
    }
}

// MARK: - Reusable Premium UI Components
struct InsightCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(color)
                .padding(10)
                .background(color.opacity(0.15))
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title2.weight(.bold))
                Text(title)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(20)
    }
}
