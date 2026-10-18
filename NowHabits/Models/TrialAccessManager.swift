import Foundation
import Observation
import UserNotifications

struct TrialTimeline: Equatable {
    let startDate: Date
    let reminderDate: Date
    let finalReminderDate: Date
    let endDate: Date

    init(startDate: Date, calendar: Calendar = .current) {
        self.startDate = startDate
        self.reminderDate = calendar.date(byAdding: .day, value: 2, to: startDate) ?? startDate
        self.finalReminderDate = calendar.date(byAdding: .day, value: 6, to: startDate) ?? startDate
        self.endDate = calendar.date(byAdding: .day, value: 7, to: startDate) ?? startDate
    }
}

@Observable
final class TrialAccessManager {
    static let shared = TrialAccessManager()

    static let trialStartDateKey = "trialStartDate"
    static let trialReminderNotificationID = "trial.reminder.day2"
    static let trialFinalNotificationID = "trial.reminder.day6"

    private let defaults: UserDefaults
    private let calendar: Calendar

    private(set) var trialStartDate: Date?

    /// Cache to avoid redundant scheduling of notifications for the same start date
    private var lastNotifiedStartDate: Date?

    var trialTimeline: TrialTimeline? {
        guard let trialStartDate else { return nil }
        return TrialTimeline(startDate: trialStartDate, calendar: calendar)
    }

    var isTrialActive: Bool {
        guard let timeline = trialTimeline else { return false }
        return Date() < timeline.endDate
    }

    var requiresPayment: Bool {
        trialStartDate != nil && !isTrialActive
    }

    private init(defaults: UserDefaults = .standard, calendar: Calendar = .current) {
        self.defaults = defaults
        self.calendar = calendar

        let storedTimestamp = defaults.double(forKey: Self.trialStartDateKey)
        self.trialStartDate = storedTimestamp > 0 ? Date(timeIntervalSince1970: storedTimestamp) : nil
    }

    func hasAccess(isPremium: Bool) -> Bool {
        isPremium || isTrialActive
    }

    @MainActor
    func startFreeTrial(on startDate: Date = Date()) async {
        let effectiveStartDate = trialStartDate ?? startDate
        trialStartDate = effectiveStartDate
        
        // Only update UserDefaults if stored value differs to avoid unnecessary writes
        if defaults.double(forKey: Self.trialStartDateKey) != effectiveStartDate.timeIntervalSince1970 {
            defaults.set(effectiveStartDate.timeIntervalSince1970, forKey: Self.trialStartDateKey)
        }
        
        await scheduleTrialNotifications(from: effectiveStartDate)
    }

    func refreshStoredTrialState() {
        let storedTimestamp = defaults.double(forKey: Self.trialStartDateKey)
        trialStartDate = storedTimestamp > 0 ? Date(timeIntervalSince1970: storedTimestamp) : nil
    }

    @MainActor
    func scheduleTrialNotifications(from startDate: Date) async {
        // Avoid redundant scheduling if notifications are already scheduled for this startDate
        guard lastNotifiedStartDate != startDate else { return }
        
        let center = UNUserNotificationCenter.current()

        do {
            let granted = try await center.requestAuthorization(options: [.alert, .sound, .badge])
            guard granted else { return }

            center.removePendingNotificationRequests(withIdentifiers: [
                Self.trialReminderNotificationID,
                Self.trialFinalNotificationID
            ])

            let scheduledNotifications = [
                (
                    id: Self.trialReminderNotificationID,
                    dayOffset: 2,
                    title: "Your NowHabits trial is active",
                    body: "You still have 5 days of full access in your free trial."
                ),
                (
                    id: Self.trialFinalNotificationID,
                    dayOffset: 6,
                    title: "Your NowHabits trial ends tomorrow",
                    body: "Your free trial ends tomorrow. Subscribe for $5/month to keep using NowHabits."
                )
            ]

            for notification in scheduledNotifications {
                guard let fireDate = calendar.date(byAdding: .day, value: notification.dayOffset, to: startDate),
                      fireDate > Date() else {
                    continue
                }

                let content = UNMutableNotificationContent()
                content.title = notification.title
                content.body = notification.body
                content.sound = .default

                let dateComponents = calendar.dateComponents(
                    [.year, .month, .day, .hour, .minute, .second],
                    from: fireDate
                )
                let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: false)
                let request = UNNotificationRequest(identifier: notification.id, content: content, trigger: trigger)

                try await center.add(request)
            }
            
            // Cache the startDate for which notifications have been scheduled
            lastNotifiedStartDate = startDate
        } catch {
            print("Failed to schedule trial notifications: \(error.localizedDescription)")
        }
    }
}
