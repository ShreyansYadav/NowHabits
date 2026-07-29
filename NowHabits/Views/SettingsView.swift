import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    
    // User Defaults saved automatically
    @AppStorage("isDarkMode") private var isDarkMode = false
    @AppStorage("notificationsEnabled") private var notificationsEnabled = true
    
    // Alert State
    @State private var showingDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            List {
                // MARK: - Preferences Section
                Section {
                    Toggle(isOn: $isDarkMode) {
                        Label("Dark Mode", systemImage: isDarkMode ? "moon.fill" : "sun.max.fill")
                            .foregroundStyle(isDarkMode ? .indigo : .orange)
                    }
                    .tint(.accentColor)
                    
                    Toggle(isOn: $notificationsEnabled) {
                        Label("Daily Reminders", systemImage: "bell.badge.fill")
                            .foregroundStyle(.red)
                    }
                    .tint(.accentColor)
                } header: {
                    Text("Preferences")
                } footer: {
                    Text("Global notification settings override individual habit reminders.")
                }
                
                // MARK: - Data Management Section
                Section("Data Management") {
                    Button {
                        // Action for exporting data (can be built out later)
                    } label: {
                        Label("Export Data to CSV", systemImage: "arrow.down.doc.fill")
                            .foregroundStyle(.green)
                    }
                    
                    Button(role: .destructive) {
                        showingDeleteAlert = true
                    } label: {
                        Label("Erase All Habits", systemImage: "trash.fill")
                            .foregroundStyle(.red)
                    }
                }
                
                // MARK: - About Section
                Section("About NowHabits") {
                    LabeledContent {
                        Text("1.0.0")
                            .foregroundStyle(.secondary)
                    } label: {
                        Label("Version", systemImage: "info.circle.fill")
                            .foregroundStyle(.blue)
                    }
                    
                    Link(destination: URL(string: "https://apple.com")!) {
                        Label("Privacy Policy", systemImage: "hand.raised.fill")
                            .foregroundStyle(.purple)
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Erase All Data?", isPresented: $showingDeleteAlert) {
                Button("Erase Everything", role: .destructive) {
                    deleteAllData()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to permanently delete all your habits and tracking history? This cannot be undone.")
            }
        }
    }
    
    // MARK: - Destructive Action
    private func deleteAllData() {
        do {
            try modelContext.delete(model: Habit.self)
            try modelContext.save()
        } catch {
            print("Failed to clear data: \(error.localizedDescription)")
        }
    }
}

#Preview {
    SettingsView()
}
