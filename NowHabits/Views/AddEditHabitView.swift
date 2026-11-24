//
//  AddEditHabitView.swift
//  NowHabits
//

import SwiftUI
import SwiftData

struct AddEditHabitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: AddEditHabitViewModel
    @State private var storeManager = StoreKitManager.shared
    @State private var showingPaywall = false
    @State private var hasEndDate = false
    
    let existingHabit: Habit?
    
    init(habit: Habit? = nil) {
        self.existingHabit = habit
        self._viewModel = State(initialValue: AddEditHabitViewModel(habit: habit))
        self._hasEndDate = State(initialValue: habit?.habitEndDate != nil)
    }
    
    var body: some View {
        @Bindable var vm = viewModel
        NavigationStack {
            Form {
                Section("Habit Info") {
                    TextField("Habit Name", text: $vm.habitName)
                    
                    DatePicker("Start Date", selection: $vm.habitStartedAt, displayedComponents: [.date])
                    
                    Picker("Category", selection: $vm.category) {
                        Text("Health").tag(HabitCategory.health)
                        Text("Study").tag(HabitCategory.study)
                        Text("Skill").tag(HabitCategory.skill)
                        Text("Personal").tag(HabitCategory.personal)
                        Text("Finance").tag(HabitCategory.finance)
                        Text("Other").tag(HabitCategory.other)
                    }
                    
                    Picker("Frequency", selection: $vm.habitFrequency) {
                        Text("Daily").tag(HabitFrequency.daily)
                        Text("Weekly").tag(HabitFrequency.weekly)
                        Text("Monthly").tag(HabitFrequency.monthly)
                    }
                    .pickerStyle(.segmented)
                }
                
                Section("Reminders") {
                    Toggle("Daily Reminder", isOn: $vm.reminderEnabled)
                    if vm.reminderEnabled {
                        DatePicker("Reminder Time", selection: $vm.reminderTime, displayedComponents: .hourAndMinute)
                    }
                }
                
                // Exclusive Tier Habit Banner Studio
                Section {
                    if storeManager.effectiveTier.canUseCustomBanners {
                        Toggle("Custom Habit Banner", isOn: $vm.useCustomBanner)
                        if vm.useCustomBanner {
                            TextField("Banner Tagline (e.g. MORNING RITUAL)", text: $vm.bannerText)
                            ColorPicker("Banner Color", selection: Binding(
                                get: { Color.fromHex(vm.bannerHex) ?? .purple },
                                set: { vm.bannerHex = $0.toHexString() }
                            ))
                        }
                    } else {
                        Button {
                            showingPaywall = true
                        } label: {
                            HStack {
                                Label("Custom Habit Banner", systemImage: "lock.fill")
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text("EXCLUSIVE")
                                    .font(.system(size: 10, weight: .black))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.orange.opacity(0.18), in: Capsule())
                                    .foregroundStyle(.orange)
                            }
                        }
                    }
                } header: {
                    Text("Exclusive Card Styling")
                }
                
                Section("End Date") {
                    Toggle("Set an end date", isOn: $hasEndDate)
                    if hasEndDate {
                        DatePicker(
                            "End Date",
                            selection: Binding(
                                get: { vm.habitEndDate ?? Date() },
                                set: { vm.habitEndDate = $0 }
                            ),
                            displayedComponents: [.date]
                        )
                    }
                }
                
                Section("Favourite") {
                    Toggle("Set this habit as favourite", isOn: $vm.isFavorite)
                }
            }
            .navigationTitle(existingHabit == nil ? "Add Habit" : "Edit Habit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if !hasEndDate { vm.habitEndDate = nil }
                        Task {
                            await viewModel.save(
                                to: modelContext,
                                existing: existingHabit,
                                canUseCustomBanners: storeManager.effectiveTier.canUseCustomBanners
                            )
                            dismiss()
                        }
                    }
                    .disabled(!viewModel.isValid)
                }
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView(storeKit: storeManager)
            }
        }
    }
}
