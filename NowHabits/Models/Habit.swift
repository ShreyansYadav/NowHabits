//
//  Habit.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 07/07/26.
//

import Foundation
import SwiftUI
import SwiftData

enum HabitCategory: String, Codable, CaseIterable {
    case health
    case study
    case skill
    case personal
    case finance
    case other
}

enum HabitFrequency: String, Codable, CaseIterable {
    case daily
    case weekly
    case monthly
}

@Model
final class Habit {
    var habitName: String
    var habitStartedAt: Date
    var category: HabitCategory
    var habitFrequency: HabitFrequency
    var isCompletedToday: Bool
    var habitEndDate: Date?
    var completedDays: Int
    var reminderEnabled: Bool
    var reminderTime: Date
    var isFavorite: Bool
    var progress: Double
    var sfSymbolName: String
    var colorHex: String
    var completionHistory: [Date] // Complete timestamp log storage array
    
    // NEW: Keyed by ISO Date String ("YYYY-MM-DD") -> Reflection Note
    var reflections: [String: String]
    
    init(
        habitName: String,
        habitStartedAt: Date,
        category: HabitCategory,
        habitFrequency: HabitFrequency,
        isCompletedToday: Bool,
        habitEndDate: Date? = nil,
        completedDays: Int = 0,
        reminderEnabled: Bool,
        reminderTime: Date,
        isFavorite: Bool,
        progress: Double = 0.0,
        sfSymbolName: String = "",
        colorHex: String = "#34C759",
        completionHistory: [Date] = [],
        reflections: [String: String] = [:]
    ) {
        self.habitName = habitName
        self.habitStartedAt = habitStartedAt
        self.category = category
        self.habitFrequency = habitFrequency
        self.isCompletedToday = isCompletedToday
        self.habitEndDate = habitEndDate
        self.completedDays = completedDays
        self.reminderEnabled = reminderEnabled
        self.reminderTime = reminderTime
        self.isFavorite = isFavorite
        self.progress = progress
        self.colorHex = colorHex
        self.completionHistory = completionHistory
        self.reflections = reflections
        
        if sfSymbolName.isEmpty {
            switch category {
            case .skill: self.sfSymbolName = "apple.terminal.fill"
            case .study: self.sfSymbolName = "book.closed.fill"
            case .health: self.sfSymbolName = "heart.text.clipboard.fill"
            case .finance: self.sfSymbolName = "briefcase.fill"
            case .personal: self.sfSymbolName = "laptopcomputer.and.iphone"
            case .other: self.sfSymbolName = "info.circle.text.page"
            }
        } else {
            self.sfSymbolName = sfSymbolName
        }
    }
    
    // MARK: - Reflection Journal Management
    
    /// Adds or updates a reflection entry for a specific date (defaults to today)
    func addReflection(_ text: String, for date: Date = Date()) {
        let key = Habit.dateFormatter.string(from: date)
        self.reflections[key] = text
    }
    
    /// Retrieves a reflection entry for a specific date
    func reflection(for date: Date = Date()) -> String? {
        let key = Habit.dateFormatter.string(from: date)
        return reflections[key]
    }
    
    private static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    // MARK: - Dynamic Streak & Automation Engine
    
    /// Calculates the current consecutive day streak from completion history timestamps
    var currentStreak: Int {
        let calendar = Calendar.current
        let sortedHistory = completionHistory.map { calendar.startOfDay(for: $0) }.sorted(by: >)
        
        var uniqueDates: [Date] = []
        for date in sortedHistory {
            if !uniqueDates.contains(date) {
                uniqueDates.append(date)
            }
        }
        
        guard !uniqueDates.isEmpty else { return 0 }
        
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        
        // If the most recent completion wasn't today or yesterday, the streak is broken
        guard uniqueDates[0] == today || uniqueDates[0] == yesterday else {
            return 0
        }
        
        var streak = 0
        var checkDate = uniqueDates[0]
        
        for date in uniqueDates {
            if date == checkDate {
                streak += 1
                checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
            } else {
                break
            }
        }
        
        return streak
    }
    
    /// Checks if the calendar day has rolled over and cleanly resets the interactive state
    func autoResetDailyStatus() {
        let calendar = Calendar.current
        
        if isCompletedToday {
            if let lastCompletion = completionHistory.sorted().last {
                if !calendar.isDateInToday(lastCompletion) {
                    self.isCompletedToday = false
                }
            } else {
                self.isCompletedToday = false
            }
        }
    }
}

// MARK: - Hex Color Utility Extensions
extension Habit {
    var tintColor: Color {
        Color(hex: colorHex) ?? .accentColor
    }
}

extension Color {
    init?(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }
        
        let r = Double((rgb & 0xFF0000) >> 16) / 255.0
        let g = Double((rgb & 0x00FF00) >> 8) / 255.0
        let b = Double(rgb & 0x0000FF) / 255.0
        
        self.init(red: r, green: g, blue: b)
    }
    
    func toHex() -> String {
        guard let components = UIColor(self).cgColor.components, components.count >= 3 else {
            return "#34C759"
        }
        let r = Float(components[0])
        let g = Float(components[1])
        let b = Float(components[2])
        return String(format: "#%02lX%02lX%02lX", lround(Double(r * 255)), lround(Double(g * 255)), lround(Double(b * 255)))
    }
}
