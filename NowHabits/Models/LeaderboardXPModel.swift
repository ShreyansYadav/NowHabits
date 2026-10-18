import Foundation

enum LeaderboardXPModel {
    static let xpPerHabitCompletion = 25
    static let realisticDailyHabitCompletions = 5
    static let maximumModeledUsageDays = 90
    static let fallbackUsageDays = 30

    static func realisticBotXPCap(referenceDate: Date = Date(), calendar: Calendar = .current) -> Int {
        let usageDays = modeledUsageDays(referenceDate: referenceDate, calendar: calendar)
        return usageDays * realisticDailyHabitCompletions * xpPerHabitCompletion
    }

    static func staggeredBotXP(index: Int, botCount: Int, referenceDate: Date = Date(), calendar: Calendar = .current) -> Int {
        let cap = max(xpPerHabitCompletion, realisticBotXPCap(referenceDate: referenceDate, calendar: calendar))
        let distribution: [Double] = [0.12, 0.18, 0.27, 0.35, 0.46, 0.58, 0.70, 0.81, 0.90, 0.96]
        let band = distribution[index % distribution.count]
        let cycle = index / distribution.count
        let jitter = ((index * 37 + cycle * 19) % 11) - 5
        let rawXP = Int(Double(cap) * band) + (jitter * xpPerHabitCompletion)
        let roundedXP = max(xpPerHabitCompletion, (rawXP / xpPerHabitCompletion) * xpPerHabitCompletion)
        return min(cap, roundedXP)
    }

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
