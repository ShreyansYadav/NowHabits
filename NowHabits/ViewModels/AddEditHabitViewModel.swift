//
//  AddEditHabitViewModel.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 07/07/26.
//

import Foundation
import SwiftData

@Observable
final class AddEditHabitViewModel {
    
    // MARK: - Properties
    var habitName = ""
    var habitStartedAt = Date()
    var category: HabitCategory = .personal
    var habitFrequency: HabitFrequency = .daily
    var isCompletedToday = false
    var habitEndDate: Date? = nil
    var completedDays = 0
    var reminderEnabled = false
    var reminderTime = Date()
    var isFavorite = false
    var progress = 0.0
    var sfSymbolName = ""
    var colorHex = "#34C759" // Initializer configuration tracking setting default
    
    // MARK: - Validation
    var isValid: Bool {
        !habitName.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    // MARK: - Initializer
    init(habit: Habit? = nil) {
        if let habit {
            habitName = habit.habitName
            habitStartedAt = habit.habitStartedAt
            category = habit.category
            habitFrequency = habit.habitFrequency
            isCompletedToday = habit.isCompletedToday
            habitEndDate = habit.habitEndDate
            completedDays = habit.completedDays
            reminderEnabled = habit.reminderEnabled
            reminderTime = habit.reminderTime
            isFavorite = habit.isFavorite
            progress = habit.progress
            sfSymbolName = habit.sfSymbolName
            colorHex = habit.colorHex
        } else {
            habitStartedAt = .now
            reminderTime = .now
        }
    }
    
    // MARK: - Save Logic
    func save(to context: ModelContext, existing habit: Habit? = nil) {
        if let habit {
            habit.habitName = habitName
            habit.habitStartedAt = habitStartedAt
            habit.category = category
            habit.habitFrequency = habitFrequency
            habit.isCompletedToday = isCompletedToday
            habit.habitEndDate = habitEndDate
            habit.completedDays = completedDays
            habit.reminderEnabled = reminderEnabled
            habit.reminderTime = reminderTime
            habit.isFavorite = isFavorite
            habit.progress = progress
            habit.sfSymbolName = sfSymbolName
            habit.colorHex = colorHex
        } else {
            let newHabit = Habit(
                habitName: habitName,
                habitStartedAt: habitStartedAt,
                category: category,
                habitFrequency: habitFrequency,
                isCompletedToday: isCompletedToday,
                habitEndDate: habitEndDate,
                completedDays: completedDays,
                reminderEnabled: reminderEnabled,
                reminderTime: reminderTime,
                isFavorite: isFavorite,
                progress: progress,
                sfSymbolName: sfSymbolName,
                colorHex: colorHex
            )
            context.insert(newHabit)
        }
        
        try? context.save()
    }
}
