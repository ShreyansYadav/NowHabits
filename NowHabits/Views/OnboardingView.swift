import SwiftUI

// MARK: - Onboarding Data Models
enum OnboardingScreenType {
    case hero(title: String, subtitle: String, hamsterMood: String, actionTitle: String)
    case singleSelect(title: String, subtitle: String, options: [String], hamsterMood: String)
    case multiSelect(title: String, subtitle: String, options: [String], hamsterMood: String)
    case timePicker(title: String, subtitle: String, hamsterMood: String)
    case calculatingPlan(title: String, hamsterMood: String)
    case commitmentPledge(title: String, subtitle: String, hamsterMood: String)
}

struct OnboardingStepData: Identifiable {
    let id = UUID()
    let type: OnboardingScreenType
}

// MARK: - Main 30-Screen Onboarding View
struct OnboardingView: View {
    @ObservedObject var subscriptionVM: SubscriptionViewModel
    @State private var currentStepIndex = 0
    @State private var selectedOption: String? = nil
    @State private var selectedMultiOptions: Set<String> = []
    @State private var selectedTime = Date()
    @State private var hamsterBounce = false
    @State private var calculationProgress: Double = 0.0
    
    // 30 Discrete Onboarding Steps
    private let steps: [OnboardingStepData] = [
        // Phase 1: Hook & Welcome (1–3)
        .init(type: .hero(title: "Welcome to NowHabits", subtitle: "Let's build a routine you'll actually stick to.", hamsterMood: "Excited", actionTitle: "Let's Do It")),
        .init(type: .hero(title: "Small Steps. Massive Impact.", subtitle: "You don't need a total life overhaul. Just 1% progress daily.", hamsterMood: "Happy", actionTitle: "Continue")),
        .init(type: .singleSelect(title: "What is your main focus right now?", subtitle: "Select your primary priority.", options: ["Physical Fitness", "Mental Clarity", "Productivity & Work", "Better Sleep"], hamsterMood: "Focused")),
        
        // Phase 2: Lifestyle & Assessment (4–12)
        .init(type: .singleSelect(title: "How do you feel at the end of the day?", subtitle: "Be honest—no judgment here.", options: ["Energized & Proud", "Exhausted & Behind", "Inconsistent", "Overwhelmed"], hamsterMood: "Curious")),
        .init(type: .singleSelect(title: "When do you feel most active?", subtitle: "We'll align your habits to your natural rhythm.", options: ["Early Morning", "Mid-day", "Evening", "Night Owl"], hamsterMood: "Happy")),
        .init(type: .singleSelect(title: "What usually holds you back?", subtitle: "Identifying roadblocks is the first step.", options: ["Lack of Motivation", "Forgetting / Distractions", "Too Busy", "Setting Too Many Goals"], hamsterMood: "Focused")),
        .init(type: .singleSelect(title: "Have you tried habit tracking before?", subtitle: "Help us understand your experience.", options: ["Never tried", "Tried and gave up", "Currently tracking on paper", "Used another app"], hamsterMood: "Curious")),
        .init(type: .multiSelect(title: "Which areas need the most attention?", subtitle: "Select all that apply.", options: ["Drinking Water", "Reading More", "Exercise & Gym", "Screen Time Control", "Meditation", "Journaling"], hamsterMood: "Excited")),
        .init(type: .singleSelect(title: "How much time can you commit daily?", subtitle: "Consistency beats intensity every time.", options: ["5 Minutes / Day", "15 Minutes / Day", "30 Minutes / Day", "1 Hour+ / Day"], hamsterMood: "Happy")),
        .init(type: .singleSelect(title: "How do you handle missed days?", subtitle: "We all stumble. It's about how you bounce back.", options: ["I give up completely", "I feel guilty but retry", "I get back on track next day"], hamsterMood: "Focused")),
        .init(type: .singleSelect(title: "What style of motivation works best?", subtitle: "Customize your mascot's personality.", options: ["Encouraging & Gentle", "Direct & Competitive", "Gamified & Playful"], hamsterMood: "Excited")),
        .init(type: .singleSelect(title: "What is your ideal streak goal?", subtitle: "Setting a realistic milestone first.", options: ["7-Day Sprint", "21-Day Habit Build", "66-Day Rewire"], hamsterMood: "Happy")),
        
        // Phase 3: Starter Habit Setup (13–18)
        .init(type: .hero(title: "Let's Pick Your First Habit!", subtitle: "Starting small builds momentum faster.", hamsterMood: "Excited", actionTitle: "Choose Habit")),
        .init(type: .singleSelect(title: "Pick your core starter habit:", subtitle: "You can add more later.", options: ["Drink 2L Water", "Read 10 Pages", "10 min Walk", "No Phone Before Bed", "Meditate for 5 mins"], hamsterMood: "Happy")),
        .init(type: .timePicker(title: "When should we remind you?", subtitle: "Pick a time when you're rarely interrupted.", hamsterMood: "Focused")),
        .init(type: .singleSelect(title: "How often will you complete this?", subtitle: "Daily tracking yields the highest success rate.", options: ["Every Day", "Weekdays Only", "3 Times a Week"], hamsterMood: "Happy")),
        .init(type: .singleSelect(title: "Where will you do this habit?", subtitle: "Context triggers help build automatic behavior.", options: ["At Home", "At Work / School", "Outside / Gym", "On the Go"], hamsterMood: "Curious")),
        .init(type: .singleSelect(title: "What's your reward after completion?", subtitle: "Positive reinforcement seals the habit loop.", options: ["Checking off the box", "Earning XP & Leveling Up", "Feeling Accomplished"], hamsterMood: "Excited")),
        
        // Phase 4: Gamification & Accountability (19–24)
        .init(type: .hero(title: "Level Up with XP!", subtitle: "Every habit you complete grants XP to climb global ranks.", hamsterMood: "Excited", actionTitle: "Show Ranks")),
        .init(type: .singleSelect(title: "Which League tier do you aim for?", subtitle: "Higher tiers require stronger streaks.", options: ["Bronze (Casual)", "Silver (Consistent)", "Gold (Dedicated)", "Diamond / Legend (Elite)"], hamsterMood: "Focused")),
        .init(type: .singleSelect(title: "Name your Hamster Companion:", subtitle: "Your mascot grows stronger as you build habits.", options: ["Mochi", "Peanut", "Nugget", "Sparky"], hamsterMood: "Happy")),
        .init(type: .hero(title: "Strikethrough Discipline", subtitle: "Clean, distraction-free visual progress as you conquer each day.", hamsterMood: "Focused", actionTitle: "Got It")),
        .init(type: .singleSelect(title: "Do you want friend accountability?", subtitle: "Compete or share progress with friends.", options: ["Yes, challenge friends", "Solo mode for now"], hamsterMood: "Curious")),
        .init(type: .singleSelect(title: "How strict should reminders be?", subtitle: "Notifications keep you accountable.", options: ["Gentle Nudge", "Persistent Reminders", "Strict Coach Mode"], hamsterMood: "Focused")),
        
        // Phase 5: System Commitments (25–28)
        .init(type: .hero(title: "Enable Reminders", subtitle: "Users with notifications enabled are 3x more likely to reach a 30-day streak.", hamsterMood: "Excited", actionTitle: "Enable Notifications")),
        .init(type: .hero(title: "Add Home Screen Widget", subtitle: "Keep your habits one tap away directly from your lock screen.", hamsterMood: "Happy", actionTitle: "Learn How")),
        .init(type: .commitmentPledge(title: "Make The Pledge", subtitle: "I commit to showing up for myself every day, even when motivation is low.", hamsterMood: "Focused")),
        .init(type: .hero(title: "Pledge Signed!", subtitle: "Your journey starts now.", hamsterMood: "Excited", actionTitle: "Build My Plan")),
        
        // Phase 6: Plan Generation & Completion (29–31)
        .init(type: .calculatingPlan(title: "Designing Your Custom Blueprint...", hamsterMood: "Focused")),
        .init(type: .hero(title: "Your Plan is Ready!", subtitle: "Based on your answers, you have a 92% predicted success rate.", hamsterMood: "Excited", actionTitle: "View My Plan")),
        .init(type: .hero(title: "Unlock Full Access", subtitle: "Start your streak with unlimited habit tracking and XP ranks.", hamsterMood: "Happy", actionTitle: "Start Journey"))
    ]
    
    var body: some View {
        ZStack {
            // MARK: - Prayer-Style Gradient Background
            LinearGradient(
                colors: [
                    Color(red: 0.15, green: 0.08, blue: 0.25),
                    Color(red: 0.32, green: 0.10, blue: 0.42),
                    Color(red: 0.90, green: 0.40, blue: 0.30)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Top Navigation Bar (Back Button only, NO step counter/dots)
                HStack {
                    if currentStepIndex > 0 && currentStepIndex < steps.count - 1 {
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                                currentStepIndex -= 1
                            }
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 18, weight: .bold))
                                .foregroundStyle(.white.opacity(0.8))
                                .padding(12)
                                .background(Circle().fill(Color.white.opacity(0.12)))
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 10)
                
                Spacer()
                
                // Hero Mascot Rendering
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.10))
                        .frame(width: 200, height: 200)
                        .blur(radius: 20)
                    
                    HamsterMascotView(
                        isCelebrating: currentStepIndex == steps.count - 1,
                        mood: getMoodForCurrentStep()
                    )
                    .scaleEffect(hamsterBounce ? 1.08 : 1.0)
                    .animation(.spring(response: 0.35, dampingFraction: 0.6), value: hamsterBounce)
                }
                .frame(height: 200)
                .padding(.bottom, 20)
                
                // Dynamic Content Router
                Group {
                    switch steps[currentStepIndex].type {
                    case .hero(let title, let subtitle, _, _):
                        VStack(spacing: 12) {
                            Text(title)
                                .font(.system(size: 32, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                            Text(subtitle)
                                .font(.system(size: 16, weight: .medium, design: .rounded))
                                .foregroundStyle(Color.white.opacity(0.8))
                                .multilineTextAlignment(.center)
                                .lineSpacing(4)
                        }
                        .padding(.horizontal, 28)
                        
                    case .singleSelect(let title, let subtitle, let options, _):
                        VStack(spacing: 14) {
                            Text(title)
                                .font(.system(size: 26, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                            
                            Text(subtitle)
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(Color.white.opacity(0.75))
                                .multilineTextAlignment(.center)
                            
                            VStack(spacing: 10) {
                                ForEach(options, id: \.self) { option in
                                    Button {
                                        selectedOption = option
                                        advanceStep()
                                    } label: {
                                        HStack {
                                            Text(option)
                                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                                .foregroundStyle(selectedOption == option ? .black : .white)
                                            Spacer()
                                            if selectedOption == option {
                                                Image(systemName: "checkmark.circle.fill")
                                                    .foregroundStyle(.black)
                                            }
                                        }
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 16)
                                        .background(selectedOption == option ? Color.white : Color.white.opacity(0.12))
                                        .clipShape(RoundedRectangle(cornerRadius: 16))
                                    }
                                }
                            }
                            .padding(.top, 10)
                        }
                        .padding(.horizontal, 24)
                        
                    case .multiSelect(let title, let subtitle, let options, _):
                        VStack(spacing: 12) {
                            Text(title)
                                .font(.system(size: 26, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                                .multilineTextAlignment(.center)
                            
                            Text(subtitle)
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(Color.white.opacity(0.75))
                                .multilineTextAlignment(.center)
                            
                            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                                ForEach(options, id: \.self) { option in
                                    let isSelected = selectedMultiOptions.contains(option)
                                    Button {
                                        if isSelected {
                                            selectedMultiOptions.remove(option)
                                        } else {
                                            selectedMultiOptions.insert(option)
                                        }
                                    } label: {
                                        Text(option)
                                            .font(.system(size: 14, weight: .bold, design: .rounded))
                                            .foregroundStyle(isSelected ? .black : .white)
                                            .frame(maxWidth: .infinity)
                                            .padding(.vertical, 14)
                                            .background(isSelected ? Color.white : Color.white.opacity(0.12))
                                            .clipShape(RoundedRectangle(cornerRadius: 14))
                                    }
                                }
                            }
                            .padding(.top, 8)
                        }
                        .padding(.horizontal, 24)
                        
                    case .timePicker(let title, let subtitle, _):
                        VStack(spacing: 12) {
                            Text(title)
                                .font(.system(size: 26, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                            Text(subtitle)
                                .font(.system(size: 14, weight: .medium, design: .rounded))
                                .foregroundStyle(Color.white.opacity(0.75))
                            
                            DatePicker("", selection: $selectedTime, displayedComponents: .hourAndMinute)
                                .datePickerStyle(.wheel)
                                .labelsHidden()
                                .background(Color.white.opacity(0.15))
                                .clipShape(RoundedRectangle(cornerRadius: 20))
                                .padding(.horizontal)
                        }
                        .padding(.horizontal, 24)
                        
                    case .commitmentPledge(let title, let subtitle, _):
                        VStack(spacing: 16) {
                            Text(title)
                                .font(.system(size: 28, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                            
                            Text("\"\(subtitle)\"")
                                .font(.system(size: 16, weight: .medium, design: .serif))
                                .italic()
                                .foregroundStyle(Color.white.opacity(0.9))
                                .multilineTextAlignment(.center)
                                .padding()
                                .background(Color.white.opacity(0.10))
                                .clipShape(RoundedRectangle(cornerRadius: 18))
                        }
                        .padding(.horizontal, 28)
                        
                    case .calculatingPlan(let title, _):
                        VStack(spacing: 20) {
                            Text(title)
                                .font(.system(size: 24, weight: .black, design: .rounded))
                                .foregroundStyle(.white)
                            
                            ProgressView(value: calculationProgress)
                                .tint(.white)
                                .scaleEffect(x: 1, y: 3, anchor: .center)
                                .padding(.horizontal, 40)
                        }
                        .onAppear {
                            startPlanCalculation()
                        }
                    }
                }
                .id(currentStepIndex)
                .transition(.opacity.combined(with: .move(edge: .bottom)))
                
                Spacer()
                
                // Bottom Action Button (Hidden during SingleSelect auto-advance)
                if shouldShowBottomButton() {
                    Button {
                        advanceStep()
                    } label: {
                        Text(getActionButtonTitle())
                            .font(.system(size: 18, weight: .bold, design: .rounded))
                            .foregroundStyle(.black)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 18)
                            .background(Color.white)
                            .clipShape(Capsule())
                            .shadow(color: Color.black.opacity(0.25), radius: 12, x: 0, y: 6)
                    }
                    .buttonStyle(ScaleButtonStyle())
                    .padding(.horizontal, 28)
                    .padding(.bottom, 36)
                }
            }
        }
    }
    
    // MARK: - Logic Helpers
    private func advanceStep() {
        let impact = UIImpactFeedbackGenerator(style: .medium)
        impact.impactOccurred()
        
        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
            if currentStepIndex < steps.count - 1 {
                currentStepIndex += 1
                hamsterBounce.toggle()
            } else {
                subscriptionVM.hasCompletedOnboarding = true
            }
        }
    }
    
    private func getMoodForCurrentStep() -> String {
        switch steps[currentStepIndex].type {
        case .hero(_, _, let mood, _),
             .singleSelect(_, _, _, let mood),
             .multiSelect(_, _, _, let mood),
             .timePicker(_, _, let mood),
             .calculatingPlan(_, let mood),
             .commitmentPledge(_, _, let mood):
            return mood
        }
    }
    
    private func shouldShowBottomButton() -> Bool {
        switch steps[currentStepIndex].type {
        case .singleSelect:
            return false // Auto advances upon tap
        case .calculatingPlan:
            return false // Auto advances upon progress completion
        default:
            return true
        }
    }
    
    private func getActionButtonTitle() -> String {
        switch steps[currentStepIndex].type {
        case .hero(_, _, _, let actionTitle):
            return actionTitle
        case .multiSelect:
            return "Continue"
        case .timePicker:
            return "Set Reminder Time"
        case .commitmentPledge:
            return "I Commit"
        default:
            return "Continue"
        }
    }
    
    private func startPlanCalculation() {
        calculationProgress = 0.0
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { timer in
            if calculationProgress < 1.0 {
                calculationProgress += 0.025
            } else {
                timer.invalidate()
                advanceStep()
            }
        }
    }
}
