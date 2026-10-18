import SwiftUI

struct OnboardingView: View {
    @State private var currentStepIndex = 0
    private let steps: [OnboardingStep] = OnboardingStep.allCases
    
    var body: some View {
        ZStack {
            Color.appBackground.ignoresSafeArea()
            Circle()
                .fill(Color.primaryAccent.opacity(0.10))
                .frame(width: 320, height: 320)
                .blur(radius: 60)
                .offset(x: -120, y: -200)
            Circle()
                .fill(Color.secondaryAccent.opacity(0.10))
                .frame(width: 280, height: 280)
                .blur(radius: 50)
                .offset(x: 140, y: 300)
            
            VStack {
                HStack {
                    if currentStepIndex > 0 {
                        Button {
                            goBack()
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.primary)
                                .padding(12)
                                .background(Circle().fill(Color.black.opacity(0.05)))
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 28)
                .padding(.top, 44)
                
                Spacer()
                
                let step = steps[currentStepIndex]
                switch step.type {
                case .hero:
                    VStack(spacing: 14) {
                        Text(step.title)
                            .font(.largeTitle.weight(.bold))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.primary)
                        Text(step.subtitle)
                            .font(.title3.weight(.regular))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.horizontal, 48)
                case .feature:
                    FeatureView(step: step)
                case .terms:
                    TermsView(step: step)
                }
                
                Spacer()
                
                // Bottom Action Button
                Button {
                    advanceStep()
                } label: {
                    Text(getActionButtonTitle())
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                }
                .buttonStyle(ScaleButtonStyle())
                .primaryButton(inverted: false)
                .padding(.horizontal, 28)
                .padding(.bottom, 36)
            }
        }
    }
    
    private func advanceStep() {
        if currentStepIndex < steps.count - 1 {
            currentStepIndex += 1
        }
    }
    
    private func goBack() {
        if currentStepIndex > 0 {
            currentStepIndex -= 1
        }
    }
    
    private func getActionButtonTitle() -> String {
        currentStepIndex == steps.count - 1 ? "Get Started" : "Next"
    }
}

enum OnboardingStepType {
    case hero, feature, terms
}

struct OnboardingStep: CaseIterable {
    let type: OnboardingStepType
    let title: String
    let subtitle: String
    
    static var allCases: [OnboardingStep] = [
        OnboardingStep(type: .hero, title: "Welcome to App", subtitle: "Your journey starts here."),
        OnboardingStep(type: .feature, title: "Feature 1", subtitle: "Awesome feature description."),
        OnboardingStep(type: .terms, title: "Terms & Conditions", subtitle: "Please agree to continue.")
    ]
}

struct FeatureView: View {
    let step: OnboardingStep
    var body: some View {
        Text(step.title)
            .font(.title2)
    }
}

struct TermsView: View {
    let step: OnboardingStep
    var body: some View {
        Text(step.title)
            .font(.title2)
    }
}
