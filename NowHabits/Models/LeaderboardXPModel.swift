import Foundation

enum LeaderboardXPModel {
    static let xpPerHabitCompletion = 25
    static let realisticDailyHabitCompletions = 5
    static let maximumModeledUsageDays = 90
    static let fallbackUsageDays = 30

    private static func modeledUsageDays(referenceDate: Date, calendar: Calendar) -> Int {
        guard let trialStartDate = TrialAccessManager.shared.trialStartDate else {
            return fallbackUsageDays
        }

        let startOfTrial = calendar.startOfDay(for: trialStartDate)
        let startOfReference = calendar.startOfDay(for: referenceDate)
        let elapsedDays = calendar.dateComponents([.day], from: startOfTrial, to: startOfReference).day ?? 0
        return max(1, min(maximumModeledUsageDays, elapsedDays + 1))
    }
}
