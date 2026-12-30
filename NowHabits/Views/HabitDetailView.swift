import SwiftUI
import SwiftData

struct HabitDetailView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var habit: Habit
    @State private var showingEdit = false
    @State private var showingDeleteAlert = false
    
    private let colorPalette: [(name: String, color: Color)] = [
        ("Green", .green),
        ("Blue", .blue),
        ("Pink", .pink),
        ("Orange", .orange),
        ("Purple", .purple),
        ("Red", .red),
        ("Teal", .teal)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                header

                statusCard

                ContributionGridMatrix(completionHistory: habit.completionHistory, tintColor: habit.tintColor)
                    .frame(width: 140, height: 96)
                    .padding()
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 20))

                metadataSection

                historySection
            }
            .padding()
        }
        .navigationTitle(habit.habitName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { toolbarContent }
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
        .sheet(isPresented: $showingEdit) {
            AddEditHabitView(habit: habit)
        }
    }

    // MARK: - Sections

    private var header: some View {
        HStack(alignment: .center) {
            ZStack(alignment: .bottomTrailing) {
                Image(systemName: habit.sfSymbolName)
                    .font(.system(size: 36, weight: .semibold))
                    .foregroundStyle(habit.tintColor)
                    .frame(width: 64, height: 64)
                    .background(habit.tintColor.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 16))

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
                            let isSelected = habit.colorHex == hex
                            Button {
                                habit.colorHex = hex
                                try? modelContext.save()
                            } label: {
                                Label(item.name, systemImage: isSelected ? "checkmark.circle.fill" : "circle.fill")
                            }
                        }
                    }
                } label: {
                    Image(systemName: "slider.horizontal.3")
                        .font(.system(size: 16))
                        .foregroundStyle(.blue)
                        .padding(4)
                        .background(Circle().fill(Color(.systemBackground)))
                }
                .offset(x: 4, y: 4)
            }

            VStack(alignment: .leading, spacing: 6) {
                Text(habit.habitName)
                    .font(.title2.weight(.bold))
                HStack(spacing: 8) {
                    Label("\(habit.currentStreak)d Streak", systemImage: "flame.fill")
                        .foregroundStyle(habit.currentStreak > 0 ? .orange : .secondary)
                        .font(.subheadline)
                    Text("•").foregroundStyle(.tertiary)
                    Text(habit.category.rawValue.capitalized)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer()
        }
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Status")
                    .font(.headline)
                Spacer()
                Toggle(isOn: Binding(get: { habit.isCompletedToday }, set: { newValue in
                    let xpPoints = Int((25.0 * StoreKitManager.shared.effectiveTier.xpMultiplier).rounded())
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                        habit.isCompletedToday = newValue
                        if newValue {
                            habit.completedDays += 1
                            habit.completionHistory.append(Date())
                            UserLevelManager.shared.addXP(xpPoints)
                        } else {
                            habit.completedDays = max(0, habit.completedDays - 1)
                            if !habit.completionHistory.isEmpty { habit.completionHistory.removeLast() }
                            UserLevelManager.shared.removeXP(xpPoints)
                            
                        }
                        let baseRequiredDays: Double = habit.habitFrequency == .daily ? 21.0 : (habit.habitFrequency == .weekly ? 4.0 : 1.0)
                        habit.progress = min(1.0, Double(habit.completedDays) / baseRequiredDays)
                        try? modelContext.save()
                    }
                })) {
                    EmptyView()
                }
                .labelsHidden()
            }

            ProgressView(value: habit.progress) {
                Text("Progress")
            }
            .tint(habit.tintColor)
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var metadataSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Details")
                .font(.headline)
            VStack(alignment: .leading, spacing: 6) {
                LabeledContent("Frequency") { Text(habit.habitFrequency.rawValue.capitalized) }
                LabeledContent("Started") { Text(habit.habitStartedAt, style: .date) }
                LabeledContent("Total Completions") { Text("\(habit.completedDays)") }
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
            .padding()
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Recent History")
                .font(.headline)
            if habit.completionHistory.isEmpty {
                Text("No completions yet. Start today!")
                    .foregroundStyle(.secondary)
            } else {
                ForEach(habit.completionHistory.suffix(10).reversed(), id: \.self) { date in
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(habit.tintColor)
                        Text(date, style: .date)
                        Text(date, style: .time)
                            .foregroundStyle(.secondary)
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .padding()
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button(role: .destructive) {
                showingDeleteAlert = true
            } label: {
                Image(systemName: "trash")
            }
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button {
                habit.isFavorite.toggle()
                try? modelContext.save()
            } label: {
                Label(habit.isFavorite ? "Unfavorite" : "Favorite", systemImage: habit.isFavorite ? "suit.heart.fill" : "suit.heart")
            }
            .foregroundStyle(.pink)
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button("Edit") { showingEdit = true }
        }
    }
}

#Preview {
    NavigationStack {
        HabitDetailView(
            habit: Habit(
                habitName: "Read 20 pages",
                habitStartedAt: .now,
                category: .personal,
                habitFrequency: .daily,
                isCompletedToday: false,
                habitEndDate: nil,
                completedDays: 5,
                reminderEnabled: false,
                reminderTime: .now,
                isFavorite: false,
                progress: 0.2,
                sfSymbolName: "book.fill",
                colorHex: "#4F8EF7",
                completionHistory: []
            )
        )
    }
    .modelContainer(for: Habit.self, inMemory: true)
}
