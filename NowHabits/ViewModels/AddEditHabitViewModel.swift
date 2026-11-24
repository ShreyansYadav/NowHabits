//
//  AddEditHabitViewModel.swift
//  NowHabits
//

import Foundation
import SwiftData

@Observable
@MainActor
public final class AddEditHabitViewModel {
    public var habitName = ""
    public var habitStartedAt = Date()
    public var category: HabitCategory = .personal
    public var habitFrequency: HabitFrequency = .daily
    public var isCompletedToday = false
    public var habitEndDate: Date? = nil
    public var completedDays = 0
    public var reminderEnabled = false
    public var reminderTime = Date()
    public var isFavorite = false
    public var progress = 0.0
    public var sfSymbolName = ""
    public var colorHex = "#34C759"
    
    public var useCustomBanner = false
    public var bannerHex = "#8B5CF6"
    public var bannerText = ""
    
    public var isValid: Bool {
        !habitName.trimmingCharacters(in: .whitespaces).isEmpty
    }
    
    public init(habit: Habit? = nil) {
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
            useCustomBanner = habit.hasCustomBanner
            bannerHex = habit.bannerHex.isEmpty ? "#8B5CF6" : habit.bannerHex
            bannerText = habit.bannerText
        } else {
            habitStartedAt = .now
            reminderTime = .now
        }
    }
    
    public func save(to context: ModelContext, existing habit: Habit? = nil, canUseCustomBanners: Bool) async {
        let finalBannerHex = (canUseCustomBanners && useCustomBanner) ? bannerHex : (habit?.bannerHex ?? "")
        let finalBannerText = (canUseCustomBanners && useCustomBanner) ? bannerText : (habit?.bannerText ?? "")
        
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
            habit.bannerHex = finalBannerHex
            habit.bannerText = finalBannerText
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
                colorHex: colorHex,
                bannerHex: finalBannerHex,
                bannerText: finalBannerText
            )
            context.insert(newHabit)
        }
        
        try? context.save()
        
        let notificationID = "habit.\(habitName)"
        if reminderEnabled {
            _ = await NotificationScheduler.requestPermission()
            await NotificationScheduler.scheduleDailyHabitReminder(
                id: notificationID,
                habitName: habitName,
                at: reminderTime
            )
        } else {
            NotificationScheduler.cancelReminder(id: notificationID)
        }
    }
}
