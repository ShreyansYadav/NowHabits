//
//  AddEditHabitView.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 07/07/26.
//

import SwiftUI
import SwiftData

struct AddEditHabitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: AddEditHabitViewModel
    @State private var hasEndDate = false
    @State private var endDate = Date()
    @State private var fav = false
    
    let existingHabit: Habit?
    
    init(habit: Habit? = nil) {
            self.existingHabit = habit
            self._viewModel = State(initialValue: AddEditHabitViewModel(habit: habit))
        }
    var body: some View {
        @Bindable var vm = viewModel
        NavigationStack {
            Form {
                Section("Habit Info") {
                    TextField("Habit Name", text: $vm.habitName)
                    DatePicker("Select start date", selection: $vm.habitStartedAt, displayedComponents: [.date, .hourAndMinute])
                        .datePickerStyle(.wheel)
                    Picker("Habit Category", selection: $vm.category) {
                        Text("Health").tag(HabitCategory.health)
                        Text("Study").tag(HabitCategory.study)
                        Text("Skill").tag(HabitCategory.skill)
                        Text("Personal").tag(HabitCategory.personal)
                        Text("Other").tag(HabitCategory.other)
                    }
                    .pickerStyle(.segmented)
                    Picker("Frequency of the Habit", selection: $vm.habitFrequency) {
                        Text("Daily").tag(HabitFrequency.daily)
                        Text("Weekly").tag(HabitFrequency.weekly)
                        Text("Monthly").tag(HabitFrequency.monthly)
                    }
                    .pickerStyle(.segmented)
                }
                Section("End Date") {
                    Toggle("Set an end date", isOn: $hasEndDate)
                    
                    if hasEndDate {
                        DatePicker("End Date", selection: $endDate, displayedComponents: [.date, .hourAndMinute])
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
                ToolbarItem(placement: .confirmationAction){
                    Button("Save") {
                        viewModel.save(to: modelContext, existing: existingHabit)
                        dismiss()
                    }
                    .disabled(!viewModel.isValid)
                }
            }
        }
    }
}

#Preview {
    AddEditHabitView()
}
