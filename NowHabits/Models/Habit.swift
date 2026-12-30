//
//  Habit.swift
//  NowHabits
//

import Foundation
import SwiftUI
import SwiftData
#if canImport(UIKit)
import UIKit
#endif

public enum HabitCategory: String, Codable, CaseIterable, Sendable {
    case health
    case study
    case skill
    case personal
    case finance
    case other
}

public enum HabitFrequency: String, Codable, CaseIterable, Sendable {
    case daily
    case weekly
    case monthly
}

@Model
public final class Habit {
    public var habitName: String
    public var habitStartedAt: Date
    public var category: HabitCategory
    public var habitFrequency: HabitFrequency
    public var isCompletedToday: Bool
    public var habitEndDate: Date?
    public var completedDays: Int
    public var reminderEnabled: Bool
    public var reminderTime: Date
    public var isFavorite: Bool
    public var progress: Double
    public var sfSymbolName: String
    public var colorHex: String
    public var completionHistory: [Date]
    public var reflections: [String: String]
    
    // Exclusive Tier Custom Banner Properties
    public var bannerHex: String = ""
    public var bannerText: String = ""
    
    public init(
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
        reflections: [String: String] = [:],
        bannerHex: String = "",
        bannerText: String = ""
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
        self.bannerHex = bannerHex
        self.bannerText = bannerText
        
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
    
    public func addReflection(_ text: String, for date: Date = Date()) {
        let key = Habit.dateFormatter.string(from: date)
        self.reflections[key] = text
    }
    
    public func reflection(for date: Date = Date()) -> String? {
        let key = Habit.dateFormatter.string(from: date)
        return reflections[key]
    }
    
    public static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    
    public var currentStreak: Int {
        let calendar = Calendar.current
        let sortedHistory = completionHistory.map { calendar.startOfDay(for: $0) }.sorted(by: >)
        
        var uniqueDates: [Date] = []
        for date in sortedHistory {
            if !uniqueDates.contains(date) {
                uniqueDates.append(date)
            }
        }
        
        guard !uniqueDates.isEmpty else { return 0 }
        
        // 1. Decide the max days allowed between completions based on frequency
        let allowedGapDays: Int
        switch habitFrequency {
        case .daily: allowedGapDays = 1
        case .weekly: allowedGapDays = 7
        case .monthly: allowedGapDays = 30
        }
        
        // 2. Check if the most recent completion is still within the allowed window from today
        let today = calendar.startOfDay(for: Date())
        let daysSinceLast = calendar.dateComponents([.day], from: uniqueDates[0], to: today).day ?? 0
        guard daysSinceLast <= allowedGapDays else {
            return 0
        }
        
        // 3. Count consecutive completions where the gap never exceeds allowedGapDays
        var streak = 1
        for index in 0..<(uniqueDates.count - 1) {
            let newerDate = uniqueDates[index]
            let olderDate = uniqueDates[index + 1]
            let gap = calendar.dateComponents([.day], from: olderDate, to: newerDate).day ?? 0
            
            if gap <= allowedGapDays {
                streak += 1
            } else {
                break
            }
        }
        
        return streak
    }

    
    public func autoResetDailyStatus() {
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

// MARK: - Hex Color & Custom Banner Extensions
public extension Habit {
    var tintColor: Color {
        color(from: colorHex) ?? .accentColor
    }
    
    var hasCustomBanner: Bool {
        !bannerHex.isEmpty || !bannerText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    var bannerColor: Color? {
        guard !bannerHex.isEmpty else { return nil }
        return color(from: bannerHex)
    }

    private func color(from hex: String) -> Color? {
        var value = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if value.hasPrefix("#") {
            value.removeFirst()
        }

        guard value.count == 6, let rgb = UInt32(value, radix: 16) else {
            return nil
        }

        return Color(
            red: Double((rgb >> 16) & 0xFF) / 255,
            green: Double((rgb >> 8) & 0xFF) / 255,
            blue: Double(rgb & 0xFF) / 255
        )
    }
}

