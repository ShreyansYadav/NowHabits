import SwiftUI

enum OnboardingStepType {
    case welcome
    case problemFraming
    case solutionIntro
    case inputAge
    case inputWastedHours
    case statAhaMoment
    case questionSingle(options: [String])
    case questionMulti(options: [String])
    case questionSlider(label: String, range: ClosedRange<Double>, unit: String)
    case questionInput(placeholder: String)
    case reflection
    case featureDemoHabit
    case featureDemoPet
    case reviewPrompt
// 👈 Make sure this is present
    case costComparison
    case comparisonCost
    case commitmentCheck
}

struct OnboardingStep {
    let title: String
    let subtitle: String
    let hamsterMood: String
    let hamsterCelebrating: Bool
    let actionTitle: String
}
