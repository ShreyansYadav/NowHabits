//  OnboardingState.swift
//  NowHabits
//

import Foundation
import SwiftUI
import SwiftData
import Observation

enum OnboardingStep: Int, CaseIterable, Identifiable {
    case welcome = 0
    case valueProposition = 1
    case tryHabit = 2
    case focusAreas = 3
    case motivation = 4
    case consistencyLevel = 5
    case obstacles = 6
    case dailyTime = 7
    case bestWindow = 8
    case supportStyle = 9
    case habitPreference = 10
    case pacing = 11
    case reminders = 12
    case habitCount = 13
    case identityPledge = 14
    case accountabilityCheck = 15
    case burnoutPrevention = 16
    case weeklyReviewDay = 17
    case cueSetup = 18
    case environmentDesign = 19
    case streakExpectations = 20
    case rewardMilestone = 21
    case flexibilityConfig = 22
    case audioHapticPref = 23
    case widgetSetupPrompt = 24
    case buildingPlan = 25
    case hardPaywall = 26
    case planReveal = 27
    case saveAccount = 28
    case ready = 29

    var id: Int { rawValue }

    var questionStepNumber: Int? {
        switch self {
        case .welcome, .buildingPlan, .hardPaywall, .planReveal, .saveAccount, .ready:
            return nil
        default:
            return rawValue
        }
    }

    static let totalQuestionSteps = 24
}

enum FocusAreaOption: String, CaseIterable, Identifiable {
    case health = "Health & energy"
    case fitness = "Fitness & movement"
    case focus = "Focus & productivity"
    case wellbeing = "Mental wellbeing"
    case sleep = "Sleep & recovery"
    case learning = "Learning & growth"
    case relationships = "Relationships"
    case finance = "Personal finance"

    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .health: return "drop.fill"
        case .fitness: return "figure.walk"
        case .focus: return "laptopcomputer"
        case .wellbeing: return "leaf.fill"
        case .sleep: return "moon.stars.fill"
        case .learning: return "book.closed.fill"
        case .relationships: return "heart.2.fill"
        case .finance: return "dollarsign.circle.fill"
        }
    }
    var habitCategory: HabitCategory {
        switch self {
        case .health, .fitness, .sleep: return .health
        case .focus: return .skill
        case .learning, .finance: return .study
        case .wellbeing, .relationships: return .personal
        }
    }
}

enum MotivationOption: String, CaseIterable, Identifiable {
    case control = "I'd feel more in control of my day."
    case energy = "I'd have more energy."
    case healthier = "I'd feel healthier."
    case stopProcrastinating = "I'd stop putting important things off."
    case proud = "I'd feel proud of myself."
    var id: String { rawValue }
    var symbol: String { "sparkles" }
}

enum ConsistencyLevelOption: String, CaseIterable, Identifiable {
    case starting = "I'm just getting started."
    case struggleMaintain = "I start habits, but struggle to maintain them."
    case fairlyConsistent = "I'm fairly consistent but want to improve."
    case strengthen = "I already have a routine and want to strengthen it."
    var id: String { rawValue }
    var subtitle: String { "Tailored pacing adjustment." }
    var symbol: String { "chart.bar" }
}

enum ObstacleOption: String, CaseIterable, Identifiable {
    case forget = "I forget."
    case busy = "I get busy."
    case loseMotivation = "I lose motivation."
    case tooAmbitious = "My goals feel too ambitious."
    case changingRoutine = "My routine changes often."
    case distracted = "I get distracted."
    var id: String { rawValue }
    var symbol: String { "exclamationmark.triangle" }
}

enum DailyTimeCommitment: String, CaseIterable, Identifiable {
    case five = "5 minutes"
    case ten = "10 minutes"
    case fifteen = "15 minutes"
    case twenty = "20 minutes"
    case thirty = "30 minutes"
    case flexible = "It depends on the day"
    var id: String { rawValue }
}

enum PreferredDayWindow: String, CaseIterable, Identifiable {
    case earlyMorning = "Early morning"
    case morning = "Morning"
    case afternoon = "Afternoon"
    case evening = "Evening"
    case beforeBed = "Before bed"
    case flexible = "My schedule changes"
    var id: String { rawValue }
    var symbol: String { "clock" }
}

enum SupportPreferenceOption: String, CaseIterable, Identifiable {
    case gentleReminders = "Gentle reminders"
    case seeingProgress = "Seeing my progress"
    case smallDailyGoals = "Small daily goals"
    case accountability = "Accountability"
    case keepingSimple = "Keeping things simple"
    var id: String { rawValue }
    var symbol: String { "bell" }
}

struct PlannedHabitItem: Identifiable, Equatable {
    let id = UUID()
    var title: String
    var durationLabel: String
    var slot: PlanSlot
    var category: HabitCategory
    var symbolName: String
    var colorHex: String
    var isIncluded: Bool = true
}

enum PlanSlot: String {
    case morning = "Morning"
    case daytime = "During the day"
    case evening = "Evening"
}

@Observable
@MainActor
final class OnboardingState {
    var currentStep: OnboardingStep = .welcome
    var sampleHabitCompleted: Bool = false
    var swipeConfirmed: Bool = false

    var selectedFocusAreas: Set<FocusAreaOption> = [.health, .focus]
    var selectedMotivation: MotivationOption? = .control
    var consistencyLevel: ConsistencyLevelOption? = .struggleMaintain
    var selectedObstacles: Set<ObstacleOption> = [.busy]
    var dailyTime: DailyTimeCommitment = .ten
    var preferredWindow: PreferredDayWindow = .morning
    var supportPreferences: Set<SupportPreferenceOption> = [.gentleReminders]
    var wantsReminders: Bool = true
    var reminderTime: Date = Date()
    var targetHabitCount: Int = 2
    var selectedReviewDay: String = "Sunday"
    var selectedCueStyle: String = "After my morning coffee"
    var selectedReward: String = "Quiet evening reading"

    var plannedHabits: [PlannedHabitItem] = []
    var planRationale: String = ""
    var userName: String = ""
    var userEmail: String = ""

    func goNext() {
        guard let next = OnboardingStep(rawValue: currentStep.rawValue + 1) else { return }
        if next == .buildingPlan {
            generatePersonalizedPlan()
        }
        currentStep = next
        swipeConfirmed = false
    }

    func goBack() {
        guard let prev = OnboardingStep(rawValue: currentStep.rawValue - 1) else { return }
        if prev == .buildingPlan, let q = OnboardingStep(rawValue: prev.rawValue - 1) {
            currentStep = q
        } else {
            currentStep = prev
        }
        swipeConfirmed = false
    }

    func generatePersonalizedPlan() {
        var items: [PlannedHabitItem] = []

        let chosenSlot: PlanSlot
        switch preferredWindow {
        case .earlyMorning, .morning:
            chosenSlot = .morning
        case .afternoon, .flexible:
            chosenSlot = .daytime
        case .evening, .beforeBed:
            chosenSlot = .evening
        }

        let areasToUse = Array(selectedFocusAreas) + FocusAreaOption.allCases.filter { !selectedFocusAreas.contains($0) }

        for area in areasToUse where items.count < targetHabitCount {
            let title: String
            switch area {
            case .health:
                title = "Drink a glass of water"
            case .fitness:
                title = "Move or stretch"
            case .focus:
                title = "Deep work and focus"
            case .wellbeing:
                title = "Do yoga or meditation"
            case .sleep:
                title = "Get a good amount of sleep"
            case .learning:
                title = "Learn a new topic"
            case .relationships:
                title = "Text or call a friend or family member"
            case .finance:
                title = "Review today's spending"
            }

            items.append(
                PlannedHabitItem(
                    title: title,
                    durationLabel: dailyTime.rawValue,
                    slot: chosenSlot,
                    category: area.habitCategory,
                    symbolName: area.symbol,
                    colorHex: "#75805B"
                )
            )
        }

        plannedHabits = items
        planRationale = "Your routine is designed around \(preferredWindow.rawValue.lowercased()) to ensure lasting consistency."
    }


    func finalizeAndSave(to context: ModelContext) async {
        for item in plannedHabits where item.isIncluded {
            let habit = Habit(
                habitName: item.title,
                habitStartedAt: Date(),
                category: item.category,
                habitFrequency: .daily,
                isCompletedToday: false,
                reminderEnabled: wantsReminders,
                reminderTime: reminderTime,
                isFavorite: false,
                sfSymbolName: item.symbolName,
                colorHex: item.colorHex
            )
            context.insert(habit)
        }
        try? context.save()
        
        
        // 1. If userName is not empty, save it to UserDefaults under "user_profile_name"
        if !userName.trimmingCharacters(in: .whitespaces).isEmpty {
            UserDefaults.standard.set(userName, forKey: "user_profile_name")
        }
        // 2. If userEmail is not empty, save it to UserDefaults under "user_profile_email"
        if !userEmail.trimmingCharacters(in: .whitespaces).isEmpty {
            UserDefaults.standard.set(userEmail, forKey: "user_profile_email")
        }
    }
}
