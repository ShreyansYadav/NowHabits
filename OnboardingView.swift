import SwiftUI
import SwiftData
import AuthenticationServices
import StoreKit

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var isOnboardingCompleted: Bool

    @State private var state = OnboardingState()
    @State private var selectionHaptic = false
    @State private var successHaptic = false
    @State private var showingExistingSignIn = false

    var body: some View {
        ZStack {
            OnboardingPalette.background.ignoresSafeArea()

            VStack(spacing: 0) {
                if let qStep = state.currentStep.questionStepNumber {
                    OnboardingHeaderBar(
                        currentStep: qStep,
                        totalSteps: OnboardingStep.totalQuestionSteps,
                        canGoBack: true,
                        onBack: {
                            withAnimation(reduceMotion ? .none : .easeInOut(duration: 0.28)) {
                                state.goBack()
                            }
                        }
                    )
                }

                Group {
                    switch state.currentStep {
                    case .welcome:
                        WelcomeStepView(onBegin: { advance() }, onExistingAccount: { showingExistingSignIn = true })
                    case .valueProposition:
                        StandardInfoStepView(title: "Built for Consistency", subtitle: "NowHabits helps small actions compound over time without overwhelming your schedule.", buttonTitle: "Continue", onContinue: { advance() })
                    case .tryHabit:
                        TryHabitStepView(isCompleted: $state.sampleHabitCompleted, onCompleteToggle: { successHaptic.toggle() }, onContinue: { advance() })
                    case .focusAreas:
                        FocusAreasStepView(selected: $state.selectedFocusAreas, onSelect: { selectionHaptic.toggle() }, onContinue: { advance() })
                    case .motivation:
                        SelectionEnumStepView(
                            title: "What changes if you're consistent?",
                            subtitle: "Choose your primary intrinsic driver.",
                            options: MotivationOption.allCases.map { $0.rawValue },
                            selection: Binding(
                                get: { state.selectedMotivation?.rawValue ?? "" },
                                set: { val in
                                    if !val.isEmpty {
                                        state.selectedMotivation = MotivationOption(rawValue: val)
                                    }
                                }
                            )
                        ) { advance() }

                    case .consistencyLevel:
                        SelectionEnumStepView(
                            title: "Where are you starting from?",
                            subtitle: "Calibrates initial habit difficulty.",
                            options: ConsistencyLevelOption.allCases.map { $0.rawValue },
                            selection: Binding(
                                get: { state.consistencyLevel?.rawValue ?? "" },
                                set: { val in
                                    if !val.isEmpty {
                                        state.consistencyLevel = ConsistencyLevelOption(rawValue: val)
                                    }
                                }
                            )
                        ) { advance() }
                    case .obstacles:
                        ObstaclesStepView(selected: $state.selectedObstacles, onToggle: { selectionHaptic.toggle() }, onContinue: { advance() })
                    case .dailyTime:
                        SelectionEnumStepView(title: "Daily Time Commitment", subtitle: "How much time can you give each day?", options: DailyTimeCommitment.allCases.map { $0.rawValue }, selection: Binding(get: { state.dailyTime.rawValue }, set: { val in state.dailyTime = DailyTimeCommitment(rawValue: val) ?? .ten })) { advance() }
                    case .bestWindow:
                        SelectionEnumStepView(title: "Preferred Time of Day", subtitle: "When do your energy levels peak?", options: PreferredDayWindow.allCases.map { $0.rawValue }, selection: Binding(get: { state.preferredWindow.rawValue }, set: { val in state.preferredWindow = PreferredDayWindow(rawValue: val) ?? .morning })) { advance() }
                    case .supportStyle:
                        StandardInfoStepView(title: "Supportive Pacing", subtitle: "We balance gentle accountability with complete schedule flexibility.", buttonTitle: "Continue", onContinue: { advance() })
                    case .habitPreference:
                        StandardInfoStepView(title: "Simple Daily Cues", subtitle: "Attaching new habits to existing routines guarantees high retention.", buttonTitle: "Continue", onContinue: { advance() })
                    case .pacing:
                        StandardInfoStepView(title: "Gradual Overload Protection", subtitle: "Starting small prevents early burnout and protects long-term streaks.", buttonTitle: "Continue", onContinue: { advance() })
                    case .reminders:
                        RemindersStepView(wantsReminders: $state.wantsReminders, reminderTime: $state.reminderTime, onContinue: { advance() })
                    case .habitCount:
                        HabitCountStepView(count: $state.targetHabitCount, onContinue: { advance() })
                    case .identityPledge:
                        StandardInfoStepView(title: "Identity Alignment", subtitle: "You are becoming someone who shows up for themselves daily.", buttonTitle: "Continue", onContinue: { advance() })
                    case .accountabilityCheck:
                        StandardInfoStepView(title: "Zero Guilt Architecture", subtitle: "Missed a day? NowHabits automatically adjusts without breaking your resolve.", buttonTitle: "Continue", onContinue: { advance() })
                    case .burnoutPrevention:
                        StandardInfoStepView(title: "Energy Management", subtitle: "Consistency is sustained by matching habits to your natural rhythm.", buttonTitle: "Continue", onContinue: { advance() })
                    case .weeklyReviewDay:
                        SelectionEnumStepView(title: "Weekly Review Day", subtitle: "Select a quiet day to reflect on your progress.", options: ["Sunday", "Saturday", "Wednesday"], selection: $state.selectedReviewDay) { advance() }
                    case .cueSetup:
                        SelectionEnumStepView(title: "Habit Stacking Anchor", subtitle: "What's an existing daily anchor?", options: ["After morning coffee", "After brushing teeth", "Right after lunch"], selection: $state.selectedCueStyle) { advance() }
                    case .environmentDesign:
                        StandardInfoStepView(title: "Friction Reduction", subtitle: "We help you set up your environment so good habits require zero willpower.", buttonTitle: "Continue", onContinue: { advance() })
                    case .streakExpectations:
                        StandardInfoStepView(title: "Streak Protection", subtitle: "Streaks are visual proof of dedication, not a rigid prison.", buttonTitle: "Continue", onContinue: { advance() })
                    case .rewardMilestone:
                        SelectionEnumStepView(title: "Milestone Celebration", subtitle: "How do you like to celebrate consistency?", options: ["Quiet evening reading", "Special weekend treat", "Nature walk"], selection: $state.selectedReward) { advance() }
                    case .flexibilityConfig:
                        StandardInfoStepView(title: "Dynamic Scheduling", subtitle: "Your routine adapts seamlessly when unexpected events arise.", buttonTitle: "Continue", onContinue: { advance() })
                    case .audioHapticPref:
                        StandardInfoStepView(title: "Sensory Feedback", subtitle: "Subtle haptics reinforce your wins and make completion satisfying.", buttonTitle: "Continue", onContinue: { advance() })
                    case .widgetSetupPrompt:
                        StandardInfoStepView(title: "Home Screen Glanceability", subtitle: "Add NowHabits widgets to your home screen to keep habits top of mind.", buttonTitle: "Continue", onContinue: { advance() })
                    case .buildingPlan:
                        BuildingPlanStepView(onFinished: { successHaptic.toggle(); advance() })
                    case .hardPaywall:
                        HardPaywallStepView(onContinue: { advance() })
                    case .planReveal:
                        PlanRevealStepView(state: state, onBack: { state.goBack() }, onStartPlan: { advance() })
                    case .saveAccount:
                        SaveAccountStepView(userName: $state.userName, userEmail: $state.userEmail, onContinue: { advance() })
                    case .ready:
                        ReadyStepView(habitCount: state.plannedHabits.filter(\.isIncluded).count, isConfirmed: $state.swipeConfirmed, onEnterApp: {
                            Task {
                                await state.finalizeAndSave(to: modelContext)
                                successHaptic.toggle()
                                withAnimation(.easeInOut(duration: 0.3)) { isOnboardingCompleted = true }
                            }
                        })
                    }
                }
                .id(state.currentStep)
                .transition(reduceMotion ? .opacity : .asymmetric(insertion: .opacity.combined(with: .offset(x: 18)), removal: .opacity.combined(with: .offset(x: -18))))
            }
        }
        .sheet(isPresented: $showingExistingSignIn) {
            ExistingAccountSheet { isOnboardingCompleted = true }
        }
    }

    private func advance() {
        withAnimation(reduceMotion ? .none : .easeInOut(duration: 0.3)) { state.goNext() }
    }
}

// MARK: - Sub-Step Views
private struct WelcomeStepView: View {
    let onBegin: () -> Void
    let onExistingAccount: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            EditorialLandscapeIllustration().frame(height: 290).ignoresSafeArea(edges: .bottom)
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 8) {
                    Image(systemName: "leaf.fill").foregroundStyle(OnboardingPalette.olive).padding(8).background(OnboardingPalette.softCard, in: RoundedRectangle(cornerRadius: 10))
                    Text("NowHabits").font(.system(.headline, design: .serif, weight: .semibold)).foregroundStyle(OnboardingPalette.deepBrown)
                }.padding(.top, 28)
                Spacer().frame(height: 36)
                Text("Build habits\nthat fit\nyour life.").font(.system(size: 42, weight: .regular, design: .serif)).foregroundStyle(OnboardingPalette.primaryText).lineSpacing(2)
                Text("Small, meaningful routines. A little more consistency, every day.").editorialSubheadline().padding(.top, 16)
                Spacer()
                VStack(spacing: 14) {
                    OnboardingPrimaryButton(title: "Let's begin", action: onBegin)
                    Button("I already have an account", action: onExistingAccount).font(.subheadline.weight(.medium)).foregroundStyle(OnboardingPalette.deepBrown)
                }.padding(.bottom, 24)
            }.padding(.horizontal, 28)
        }
    }
}

private struct StandardInfoStepView: View {
    let title: String
    let subtitle: String
    let buttonTitle: String
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Spacer()
            VStack(alignment: .leading, spacing: 10) {
                Text(title).editorialHeadline()
                Text(subtitle).editorialSubheadline()
            }
            Spacer()
            OnboardingPrimaryButton(title: buttonTitle, action: onContinue)
                .padding(.bottom, 24)
        }.padding(.horizontal, 24)
    }
}

private struct TryHabitStepView: View {
    @Binding var isCompleted: Bool
    let onCompleteToggle: () -> Void
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Try a habit\nright now").editorialHeadline()
                Text("See how simple and satisfying it feels to mark a small daily win.").editorialSubheadline()
            }.padding(.top, 20)
            Spacer()
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) { isCompleted.toggle() }
                onCompleteToggle()
            } label: {
                HStack(spacing: 16) {
                    Image(systemName: "drop.fill").font(.title2).foregroundStyle(OnboardingPalette.olive).padding(14).background(OnboardingPalette.softCard, in: RoundedRectangle(cornerRadius: 14))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Drink a glass of water").font(.system(.headline, design: .default, weight: .semibold)).foregroundStyle(OnboardingPalette.primaryText).strikethrough(isCompleted)
                        Text("Daily · 1 minute").font(.caption).foregroundStyle(OnboardingPalette.secondaryText)
                    }
                    Spacer()
                    ZStack {
                        Circle().stroke(isCompleted ? OnboardingPalette.olive : OnboardingPalette.border, lineWidth: 2).frame(width: 30, height: 30)
                        if isCompleted {
                            Circle().fill(OnboardingPalette.olive).frame(width: 30, height: 30)
                            Image(systemName: "checkmark").font(.system(size: 13, weight: .bold)).foregroundStyle(.white)
                        }
                    }
                }.padding(18).background(OnboardingPalette.elevatedCard, in: RoundedRectangle(cornerRadius: 20))
            }.buttonStyle(.plain)
            Spacer()
            OnboardingPrimaryButton(title: "Continue", action: onContinue).padding(.bottom, 24)
        }.padding(.horizontal, 24)
    }
}

private struct FocusAreasStepView: View {
    @Binding var selected: Set<FocusAreaOption>
    let onSelect: () -> Void
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("What would you like to make better?").editorialHeadline()
                Text("Choose areas that matter most right now.").editorialSubheadline()
            }.padding(.top, 16)
            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(FocusAreaOption.allCases) { opt in
                        let isSel = selected.contains(opt)
                        Button {
                            withAnimation { if isSel { selected.remove(opt) } else { selected.insert(opt) } }
                            onSelect()
                        } label: {
                            VStack(spacing: 8) {
                                Image(systemName: opt.symbol).font(.title2).foregroundStyle(isSel ? .white : OnboardingPalette.olive)
                                Text(opt.rawValue).font(.subheadline.weight(.medium)).foregroundStyle(OnboardingPalette.primaryText).multilineTextAlignment(.center)
                            }
                            .padding(14).frame(maxWidth: .infinity, minHeight: 110)
                            .background(RoundedRectangle(cornerRadius: 16).fill(isSel ? OnboardingPalette.softCard : OnboardingPalette.elevatedCard))
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(isSel ? OnboardingPalette.olive : OnboardingPalette.border, lineWidth: isSel ? 2 : 1))
                        }
                    }
                }
            }
            OnboardingPrimaryButton(title: "Continue", isDisabled: selected.isEmpty, action: onContinue).padding(.bottom, 24)
        }.padding(.horizontal, 24)
    }
}

private struct SelectionEnumStepView: View {
    let title: String
    let subtitle: String
    let options: [String]
    @Binding var selection: String
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title).editorialHeadline()
                Text(subtitle).editorialSubheadline()
            }.padding(.top, 16)
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(options, id: \.self) { opt in
                        OnboardingOptionCard(title: opt, symbol: "circle", isSelected: selection == opt) {
                            selection = opt
                            onContinue()
                        }
                    }
                }
            }
        }.padding(.horizontal, 24)
    }
}

private struct ObstaclesStepView: View {
    @Binding var selected: Set<ObstacleOption>
    let onToggle: () -> Void
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text("What usually gets in the way?").editorialHeadline()
                Text("Select obstacles to overcome.").editorialSubheadline()
            }.padding(.top, 16)
            ScrollView {
                VStack(spacing: 10) {
                    ForEach(ObstacleOption.allCases) { opt in
                        let isSel = selected.contains(opt)
                        OnboardingOptionCard(title: opt.rawValue, symbol: opt.symbol, isSelected: isSel) {
                            withAnimation { if isSel { selected.remove(opt) } else { selected.insert(opt) } }
                            onToggle()
                        }
                    }
                }
            }
            OnboardingPrimaryButton(title: "Continue", isDisabled: selected.isEmpty, action: onContinue).padding(.bottom, 24)
        }.padding(.horizontal, 24)
    }
}

private struct RemindersStepView: View {
    @Binding var wantsReminders: Bool
    @Binding var reminderTime: Date
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Gentle Reminders").editorialHeadline()
                Text("Choose whether you'd like a daily notification.").editorialSubheadline()
            }.padding(.top, 16)
            Toggle("Enable Daily Reminder", isOn: $wantsReminders).tint(OnboardingPalette.olive)
            if wantsReminders {
                DatePicker("Reminder Time", selection: $reminderTime, displayedComponents: .hourAndMinute)
            }
            Spacer()
            OnboardingPrimaryButton(title: "Continue", action: onContinue).padding(.bottom, 24)
        }.padding(.horizontal, 24)
    }
}

private struct HabitCountStepView: View {
    @Binding var count: Int
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Starting Habits").editorialHeadline()
                Text("How many habits do you want to start with?").editorialSubheadline()
            }.padding(.top, 16)
            Stepper("Habits: \(count)", value: $count, in: 1...5).padding()
                .background(OnboardingPalette.elevatedCard, in: RoundedRectangle(cornerRadius: 14))
            Spacer()
            OnboardingPrimaryButton(title: "Continue", action: onContinue).padding(.bottom, 24)
        }.padding(.horizontal, 24)
    }
}

private struct BuildingPlanStepView: View {
    let onFinished: () -> Void
    @State private var progress = 0.0

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            ProgressView(value: progress).tint(OnboardingPalette.olive).padding(.horizontal, 40)
            Text("Building your personalized plan...").editorialHeadline().multilineTextAlignment(.center)
            Spacer()
        }
        .task {
            for i in 1...100 {
                try? await Task.sleep(for: .milliseconds(15))
                progress = Double(i) / 100.0
            }
            onFinished()
        }
    }
}

private struct HardPaywallStepView: View {
    @State private var storeManager = StoreKitManager.shared
    @State private var selectedTier: SubscriptionTier = .pro
    let onContinue: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            VStack(spacing: 8) {
                Text("Unlock Exclusive Studio").editorialHeadline()
                Text("Start your 7-day trial to unlock unlimited habits and custom themes.").editorialSubheadline().multilineTextAlignment(.center)
            }.padding(.top, 16)
            Spacer()
            VStack(spacing: 12) {
                ForEach([SubscriptionTier.pro, .exclusive], id: \.self) { tier in
                    Button { selectedTier = tier } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("NowHabits \(tier.displayName)").font(.headline.weight(.bold))
                                Text("7-day free trial included").font(.caption).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: selectedTier == tier ? "checkmark.circle.fill" : "circle").foregroundStyle(OnboardingPalette.olive)
                        }.padding(16).background(OnboardingPalette.elevatedCard, in: RoundedRectangle(cornerRadius: 16))
                    }.buttonStyle(.plain)
                }
            }
            Spacer()
            OnboardingPrimaryButton(title: "Start Free Trial & Continue") {
                Task {
                    _ = await storeManager.purchase(tier: selectedTier, period: .annual)
                    onContinue()
                }
            }
            Button("Continue with Free Plan", action: onContinue).font(.footnote.weight(.medium)).foregroundStyle(OnboardingPalette.secondaryText).padding(.bottom, 20)
        }
        .padding(.horizontal, 24)
        .task{
            if storeManager.products.isEmpty {
                await storeManager.loadProducts()
            }
        }
    }
}

private struct PlanRevealStepView: View {
    @Bindable var state: OnboardingState
    let onBack: () -> Void
    let onStartPlan: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Button("Adjust", action: onBack).font(.subheadline).foregroundStyle(OnboardingPalette.deepBrown).padding(.top, 12)
            Text("Your Starting Plan").editorialHeadline()
            Text(state.planRationale).editorialSubheadline()
            ScrollView {
                VStack(spacing: 12) {
                    ForEach($state.plannedHabits) { $item in
                        HStack {
                            Image(systemName: item.symbolName).foregroundStyle(OnboardingPalette.olive)
                            TextField("Habit", text: $item.title).font(.subheadline.weight(.semibold))
                            Spacer()
                            Toggle("", isOn: $item.isIncluded).labelsHidden().tint(OnboardingPalette.olive)
                        }.padding(14).background(OnboardingPalette.elevatedCard, in: RoundedRectangle(cornerRadius: 16))
                    }
                }
            }
            OnboardingPrimaryButton(title: "Start my plan", action: onStartPlan).padding(.bottom, 24)
        }.padding(.horizontal, 24)
    }
}

private struct SaveAccountStepView: View {
    @Binding var userName: String
    @Binding var userEmail: String
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Save Your Routine").editorialHeadline()
                Text("Keep your progress synced across devices.").editorialSubheadline()
            }.padding(.top, 24)
            TextField("Your name", text: $userName).padding(14).background(OnboardingPalette.elevatedCard, in: RoundedRectangle(cornerRadius: 12))
            TextField("Email address", text: $userEmail).keyboardType(.emailAddress).padding(14).background(OnboardingPalette.elevatedCard, in: RoundedRectangle(cornerRadius: 12))
            Spacer()
            OnboardingPrimaryButton(title: "Continue", action: onContinue).padding(.bottom, 28)
        }.padding(.horizontal, 24)
    }
}

private struct ReadyStepView: View {
    let habitCount: Int
    @Binding var isConfirmed: Bool
    let onEnterApp: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            EditorialLandscapeIllustration().frame(height: 240).ignoresSafeArea(edges: .bottom)
            VStack(alignment: .leading, spacing: 20) {
                Spacer()
                Text("You are ready.").font(.system(size: 38, weight: .regular, design: .serif)).foregroundStyle(OnboardingPalette.primaryText)
                Text("Your routine is set. Swipe below to enter NowHabits.").editorialSubheadline()
                Spacer()
                SwipeConfirmButton(title: "Swipe to enter NowHabits", isConfirmed: $isConfirmed, onConfirm: onEnterApp)
                    .padding(.bottom, 32)
            }.padding(.horizontal, 28)
        }
    }
}

private struct ExistingAccountSheet: View {
    @Environment(\.dismiss) private var dismiss
    let onSignedIn: () -> Void

    var body: some View {
        NavigationStack {
            SignInView().toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Close") { dismiss() } }
            }
            .onChange(of: AuthManager.shared.isSignedIn) { _, signedIn in
                if signedIn { dismiss(); onSignedIn() }
            }
        }
    }
}
