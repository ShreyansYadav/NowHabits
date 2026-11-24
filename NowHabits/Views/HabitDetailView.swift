//
//  HabitDetailView.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 08/07/26.
//

import SwiftUI
import SwiftData

struct HabitDetailScreen: View {
    @Bindable var habit: Habit
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var showingEditSheet = false
    @State private var showingDeleteAlert = false
    
    // Preset design palette options
    private let colorPalette: [(name: String, color: Color)] = [
        ("Green", .green), ("Blue", .blue), ("Pink", .pink),
        ("Orange", .orange), ("Purple", .purple), ("Red", .red), ("Teal", .teal)
    ]
    
    // Efficiently handle large completionHistory data off main thread (if > 1000 entries)
    // and release heavy data on disappear to free memory.
    // This avoids holding large arrays in @State or @Observable unnecessarily.
    @State private var filteredCompletionHistory: [Date] = []
    
    var body: some View {
        List {
            // MARK: - Habit Status Header
            Section {
                HStack {
                    Spacer()
                    VStack(spacing: 8) {
                        
                        ZStack(alignment: .bottomTrailing) {
                            // Uses custom individual configurations
                            Image(systemName: habit.sfSymbolName)
                                .foregroundStyle(habit.tintColor)
                                .font(.system(size: 64))
                                .frame(width: 80, height: 80)
                            
                            // Interactive Customize Assets Menu
                            Menu {
                                Section("Choose Distinct Icon") {
                                    Button { habit.sfSymbolName = "apple.terminal.fill"; try? modelContext.save() } label: { Label("Terminal", systemImage: "apple.terminal.fill") }
                                    Button { habit.sfSymbolName = "figure.outdoor.cycle"; try? modelContext.save() } label: { Label("Sports / Workout", systemImage: "figure.outdoor.cycle") }
                                    Button { habit.sfSymbolName = "guitars.fill"; try? modelContext.save() } label: { Label("Guitar / Music", systemImage: "guitars.fill") }
                                    Button { habit.sfSymbolName = "character.book.closed.fill"; try? modelContext.save() } label: { Label("Language / Study", systemImage: "character.book.closed.fill") }
                                    Button { habit.sfSymbolName = "flame.fill"; try? modelContext.save() } label: { Label("Flame", systemImage: "flame.fill") }
                                    Button { habit.sfSymbolName = "star.fill"; try? modelContext.save() } label: { Label("Star", systemImage: "star.fill") }
                                }
                                
                                Section("Choose Custom Tint") {
                                    ForEach(colorPalette, id: \.name) { item in
                                        let hex = item.color.toHex() ?? "#000000"
                                        Button {
                                            habit.colorHex = hex
                                            try? modelContext.save()
                                        } label: {
                                            Label(item.name, systemImage: habit.colorHex == hex ? "checkmark.circle.fill" : "circle.fill")
                                        }
                                    }
                                }
                            } label: {
                                Image(systemName: "slider.horizontal.3")
                                    .font(.system(size: 20))
                                    .foregroundStyle(.blue)
                                    .padding(6)
                                    .background(Circle().fill(Color(.systemBackground)))
                            }
                            .offset(x: 6, y: 6)
                        }
                        
                        Text(habit.habitName)
                            .font(.title2)
                            .bold()
                            .multilineTextAlignment(.center)
                            .padding(.top, 4)
                        
                        Text(habit.category.rawValue.capitalized)
                            .font(.subheadline)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 4)
                            .background(habit.tintColor.opacity(0.15))
                            .cornerRadius(8)
                    }
                    Spacer()
                }
                .padding(.vertical, 8)
            }
            .listRowBackground(Color.clear)
            
            // MARK: - Current Progress Section
            Section("Current Progress") {
                Toggle("Completed Today", isOn: Binding(
                    get: { habit.isCompletedToday },
                    set: { newValue in
                        // Only update the model and save if the value actually changed to avoid redundant saves
                        if habit.isCompletedToday != newValue {
                            habit.isCompletedToday = newValue
                            
                            if newValue {
                                habit.completedDays += 1
                                habit.completionHistory.append(Date()) // Tracks the EXACT time of completion!
                            } else {
                                habit.completedDays = max(0, habit.completedDays - 1)
                                if !habit.completionHistory.isEmpty {
                                    habit.completionHistory.removeLast() // Undoes the timestamp if toggled off
                                }
                            }
                            
                            let totalDaysRequired: Double
                            switch habit.habitFrequency {
                            case .daily: totalDaysRequired = 21.0
                            case .weekly: totalDaysRequired = 4.0
                            case .monthly: totalDaysRequired = 1.0
                            }
                            
                            habit.progress = min(1.0, Double(habit.completedDays) / totalDaysRequired)
                            try? modelContext.save()
                        }
                    }
                ))
                .tint(.green)
                
                LabeledContent("Days Completed") {
                    Text("\(habit.completedDays) days")
                        .bold()
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Total Progress: \(habit.progress.formatted(.percent.precision(.fractionLength(0))))")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    ProgressView(value: habit.progress)
                        .tint(habit.tintColor)
                }
                .padding(.vertical, 4)
            }
            
            // MARK: - Habit Info
            Section("Habit Info") {
                LabeledContent("Habit Name", value: habit.habitName)
                LabeledContent("Start Date", value: habit.habitStartedAt.formatted(date: .abbreviated, time: .omitted))
                LabeledContent("Frequency", value: habit.habitFrequency.rawValue.capitalized)
            }
            
            // MARK: - Danger Zone Action
            Section {
                Button(role: .destructive) {
                    showingDeleteAlert = true
                } label: {
                    HStack {
                        Spacer()
                        Label("Delete Habit", systemImage: "trash")
                        Spacer()
                    }
                }
            }
        }
        // Efficiency: Perform any heavy filtering or analysis on completionHistory off the main thread
        // if the history is large (> 1000 entries) to avoid blocking UI.
        // Release any heavy data on disappear to free memory.
        .onAppear {
            if habit.completionHistory.count > 1000 {
                Task {
                    let filtered = habit.completionHistory.filter { _ in true } // Example placeholder for potential filtering
                    await MainActor.run {
                        filteredCompletionHistory = filtered
                    }
                }
            } else {
                filteredCompletionHistory = habit.completionHistory
            }
        }
        .onDisappear {
            // Clearing heavy data references to free memory
            filteredCompletionHistory.removeAll()
        }
        .navigationTitle("Habit Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    habit.isFavorite.toggle()
                    try? modelContext.save()
                } label: {
                    Label(
                        habit.isFavorite ? "Unfavorite" : "Favorite",
                        systemImage: habit.isFavorite ? "suit.heart.fill" : "suit.heart"
                    )
                }
                .foregroundStyle(.pink)
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                Button("Edit") {
                    showingEditSheet = true
                }
            }
        }
        .sheet(isPresented: $showingEditSheet) {
            NavigationStack {
                AddEditHabitView(habit: habit)
            }
        }
        .alert("Delete Habit?", isPresented: $showingDeleteAlert) {
            Button("Delete", role: .destructive) {
                modelContext.delete(habit)
                try? modelContext.save()
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to permanently delete '\(habit.habitName)'? This action cannot be undone.")
        }
    }
}

