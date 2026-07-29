import Foundation
import Observation

// MARK: - Clock abstraction for testability

public protocol Clock {
    func now() -> Date
}

public struct SystemClock: Clock {
    public init() {}
    public func now() -> Date { Date() }
}

public final class DebugClock: Clock {
    private var _now: Date
    public init(startAt date: Date) { self._now = date }
    public func now() -> Date { _now }
    public func advance(days: Int, calendar: Calendar = .current) {
        _now = calendar.date(byAdding: .day, value: days, to: _now) ?? _now
    }
    public func reset(to date: Date) { _now = date }
}

// MARK: - StreakStore
@Observable
public final class StreakStore {
    public private(set) var streak: Int
    public private(set) var lastCompletedDay: Date?

    private let clock: Clock
    private let calendar: Calendar

    public init(streak: Int = 0, lastCompletedDay: Date? = nil, clock: Clock = SystemClock(), calendar: Calendar = .current) {
        self.streak = streak
        self.lastCompletedDay = lastCompletedDay
        self.clock = clock
        self.calendar = calendar
    }

    // Completing once on a day must set the streak to 1.
    // Completing on the next calendar day must increment the streak.
    // Completing twice on the same day must not change the streak.
    // Missing at least one calendar day resets the streak to 1 on next completion.
    public func completeToday() {
        let today = calendar.startOfDay(for: clock.now())

        guard let last = lastCompletedDay.map({ calendar.startOfDay(for: $0) }) else {
            // First ever completion
            streak = 1
            lastCompletedDay = today
            return
        }

        if today == last {
            // Duplicate completion on the same calendar day: no change
            return
        }

        if let nextDay = calendar.date(byAdding: .day, value: 1, to: last), calendar.isDate(today, inSameDayAs: nextDay) {
            // Consecutive calendar day
            streak += 1
            lastCompletedDay = today
            return
        }

        // Missed at least one calendar day
        streak = 1
        lastCompletedDay = today
    }
}
