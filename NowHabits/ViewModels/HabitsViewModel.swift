import Foundation
import SwiftData
import Observation

@Observable
final class HabitsViewModel {

    var searchText = ""
    var showingAddSheet = false

    // MARK: - Search Filtering
    func filterHabits(_ habits: [Habit]) -> [Habit] {
        if searchText.isEmpty {
            return habits
        }

        return habits.filter {
            $0.habitName.localizedCaseInsensitiveContains(searchText)
        }
    }
    
    // MARK: - SwiftData Operations
    func delete(_ habit: Habit, context: ModelContext) {
        context.delete(habit)
    }
    
    // MARK: - Toggle Habit & XP Logic
    func toggleHabit(_ habit: Habit, levelManager: UserLevelManager) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        
        habit.isCompletedToday.toggle()
        
        if habit.isCompletedToday {
            // Append today's timestamp to log completion
            habit.completionHistory.append(Date())
            habit.completedDays += 1
            levelManager.addXP(25) // +25 XP in LOCKED style
        } else {
            // Remove today's completions if untoggled
            habit.completionHistory.removeAll { calendar.isDate($0, inSameDayAs: today) }
            habit.completedDays = max(0, habit.completedDays - 1)
            levelManager.removeXP(25)
        }
    }
}
