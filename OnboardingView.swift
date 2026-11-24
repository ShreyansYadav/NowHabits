//
//  OnboardingView.swift
//  NowHabits
//

import SwiftUI
import SwiftData

enum OnboardingStepKind: Sendable {
    case hero(title: String, subtitle: String, icon: String, cta: String)
    case singleSelect(title: String, subtitle: String, options: [String], icon: String)
    case habitPicker(title: String, subtitle: String, options: [String], icon: String)
    case reminderTime(title: String, subtitle: String, icon: String)
    case notificationsPrompt(title: String, subtitle: String, icon: String)
    case planReady(title: String, subtitle: String, icon: String)
}

struct OnboardingStepItem: Identifiable, Sendable {
    let id = UUID()
    let kind: OnboardingStepKind
}

struct OnboardingView: View {
    @Environment(\.modelContext) private var modelContext
    @Binding var isOnboardingCompleted: Bool

    @State private var currentIndex = 0
    @State private var selectedFocus: String? = "Productivity & Work"
    @State private var selectedHabitName: String = "Read 10 Pages"
    @State private var reminderTime: Date = Calendar.current.date(bySettingHour: 9, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var notificationsGranted = false
    @State private var showingTimeline = false
    @State private var showingPaywall = false
    @State private var hapticTrigger = false

    private let storeManager = StoreKitManager.shared
    private let trialManager = TrialAccessManager.shared

    private let steps: [OnboardingStepItem] = [
        .init(kind: .hero(
            title: "Welcome to NowHabits",
            subtitle: "Build unbreakable daily routines with visual momentum and zero clutter.",
            icon: "sparkles",
            cta: "Get Started"
        )),
        .init(kind: .singleSelect(
            title: "What's your main focus?",
            subtitle: "We'll tailor your starter blueprint around your primary goal.",
            options: ["Physical Fitness", "Mental Clarity", "Productivity & Work", "Better Sleep"],
            icon: "target"
        )),
        .init(kind: .habitPicker(
            title: "Choose your first habit",
            subtitle: "Starting with one clear daily habit increases consistency by 4x.",
            options: ["Drink 2L Water", "Read 10 Pages", "15 min Walk", "Meditate 5 mins", "No Phone Before Bed"],
            icon: "flame.fill"
        )),
        .init(kind: .reminderTime(
            title: "When should we remind you?",
            subtitle: "Pick a time when you can reliably show up for yourself.",
            icon: "clock.badge.checkmark.fill"
        )),
        .init(kind: .notificationsPrompt(
            title: "Stay on Track",
            subtitle: "Users with daily reminders enabled are 3x more likely to hit a 30-day streak.",
            icon: "bell.badge.fill"
        )),
        .init(kind: .planReady(
            title: "Your Blueprint is Ready",
            subtitle: "Start with a free 7-day Pro trial, or explore NowHabits Free anytime.",
            icon: "checkmark.seal.fill"
        ))
    ]

    private var progress: Double {
        Double(currentIndex + 1) / Double(steps.count)
    }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            Circle()
                .fill(Color.purple.opacity(0.16))
                .frame(width: 360, height: 360)
                .blur(radius: 75)
                .offset(x: -110, y: -230)

            Circle()
                .fill(Color.indigo.opacity(0.14))
                .frame(width: 300, height: 300)
                .blur(radius: 65)
                .offset(x: 130, y: 280)

            VStack(spacing: 0) {
                HStack(spacing: 14) {
                    if currentIndex > 0 {
                        Button {
                            withAnimation(.spring(response: 0.38, dampingFraction: 0.8)) {
                                currentIndex -= 1
                            }
                            hapticTrigger.toggle()
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.primary)
                                .frame(width: 38, height: 38)
                                .background(.ultraThinMaterial, in: Circle())
                        }
                    } else {
                        Spacer().frame(width: 38, height: 38)
                    }

                    ProgressView(value: progress)
                        .tint(.purple)
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: progress)

                    Text("\(currentIndex + 1)/\(steps.count)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
                .padding(.horizontal, 24)
                .padding(.top, 16)

                Spacer()

                ZStack {
                    Circle()
                        .fill(Color.purple.opacity(0.14))
                        .frame(width: 112, height: 112)

                    Image(systemName: currentIcon)
                        .font(.system(size: 46, weight: .bold))
                        .foregroundStyle(Color.purple.gradient)
                        .contentTransition(.symbolEffect(.replace))
                }
                .padding(.bottom, 24)

                Group {
                    switch steps[currentIndex].kind {
                    case .hero(let title, let subtitle, _, _):
                        stepHeader(title: title, subtitle: subtitle)

                    case .singleSelect(let title, let subtitle, let options, _):
                        VStack(spacing: 18) {
                            stepHeader(title: title, subtitle: subtitle)
                            optionList(options: options, selected: selectedFocus) { choice in
                                selectedFocus = choice
                                advance()
                            }
                        }

                    case .habitPicker(let title, let subtitle, let options, _):
                        VStack(spacing: 18) {
                            stepHeader(title: title, subtitle: subtitle)
                            optionList(options: options, selected: selectedHabitName) { choice in
                                selectedHabitName = choice
                                advance()
                            }
                        }

                    case .reminderTime(let title, let subtitle, _):
                        VStack(spacing: 18) {
                            stepHeader(title: title, subtitle: subtitle)
                            DatePicker("", selection: $reminderTime, displayedComponents: .hourAndMinute)
                                .datePickerStyle(.wheel)
                                .labelsHidden()
                                .padding()
                                .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                                .padding(.horizontal, 28)
                        }

                    case .notificationsPrompt(let title, let subtitle, _):
                        VStack(spacing: 16) {
                            stepHeader(title: title, subtitle: subtitle)
                            Label(
                                notificationsGranted ? "Reminders Enabled" : "Daily reminder at \(reminderTime.formatted(date: .omitted, time: .shortened))",
                                systemImage: notificationsGranted ? "checkmark.circle.fill" : "bell.fill"
                            )
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(notificationsGranted ? .green : .purple)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 10)
                            .background(.ultraThinMaterial, in: Capsule())
                        }

                    case .planReady(let title, let subtitle, _):
                        VStack(spacing: 18) {
                            stepHeader(title: title, subtitle: subtitle)

                            VStack(alignment: .leading, spacing: 10) {
                                Label("Starter Habit: \(selectedHabitName)", systemImage: "flame.fill")
                                Label("Daily Reminder: \(reminderTime.formatted(date: .omitted, time: .shortened))", systemImage: "bell.fill")
                                Label("Focus Area: \(selectedFocus ?? "Consistency")", systemImage: "target")
                            }
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(18)
                            .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                            .padding(.horizontal, 28)
                        }
                    }
                }
                .id(currentIndex)
                .transition(.asymmetric(
                    insertion: .opacity.combined(with: .move(edge: .trailing)),
                    removal: .opacity.combined(with: .move(edge: .leading))
                ))

                Spacer()

                bottomControls
                    .padding(.horizontal, 24)
                    .padding(.bottom, 28)
            }
        }
        .sensoryFeedback(.impact(weight: .medium), trigger: hapticTrigger)
        .fullScreenCover(isPresented: $showingTimeline) {
            if let timeline = trialManager.trialTimeline {
                TrialTimelineView(timeline: timeline, showsContinueButton: true) {
                    showingTimeline = false
                    isOnboardingCompleted = true
                }
            }
        }
        .sheet(isPresented: $showingPaywall, onDismiss: {
            isOnboardingCompleted = true
        }) {
            PaywallView(storeKit: storeManager)
        }
    }

    @ViewBuilder
    private var bottomControls: some View {
        switch steps[currentIndex].kind {
        case .singleSelect, .habitPicker:
            EmptyView()

        case .notificationsPrompt:
            VStack(spacing: 12) {
                Button {
                    Task {
                        notificationsGranted = await NotificationScheduler.requestPermission()
                        advance()
                    }
                } label: {
                    Text("Enable Daily Reminders")
                        .font(.headline.weight(.bold))
                        .primaryButton()
                }

                Button("Skip for now") {
                    advance()
                }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.secondary)
            }

        case .planReady:
            VStack(spacing: 12) {
                Button {
                    Task {
                        await createStarterHabit()
                        await trialManager.startFreeTrial()
                        showingTimeline = true
                    }
                } label: {
                    Text("Start 7-Day Free Trial")
                        .font(.headline.weight(.bold))
                        .primaryButton()
                }

                HStack(spacing: 18) {
                    Button("See Pro & Exclusive Plans") {
                        Task {
                            await createStarterHabit()
                            showingPaywall = true
                        }
                    }
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(.purple)

                    Button("Continue Free") {
                        Task {
                            await createStarterHabit()
                            isOnboardingCompleted = true
                        }
                    }
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                }
            }

        default:
            Button {
                advance()
            } label: {
                Text(ctaTitle)
                    .font(.headline.weight(.bold))
                    .primaryButton()
            }
        }
    }

    private func stepHeader(title: String, subtitle: String) -> some View {
        VStack(spacing: 10) {
            Text(title)
                .font(.system(size: 28, weight: .black, design: .rounded))
                .multilineTextAlignment(.center)
            Text(subtitle)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
        }
    }

    private func optionList(options: [String], selected: String?, onTap: @escaping (String) -> Void) -> some View {
        VStack(spacing: 10) {
            ForEach(options, id: \.self) { option in
                let isSelected = selected == option
                Button {
                    onTap(option)
                } label: {
                    HStack {
                        Text(option)
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundStyle(isSelected ? .white : .primary)
                        Spacer()
                        Image(systemName: isSelected ? "checkmark.circle.fill" : "chevron.right")
                            .foregroundStyle(isSelected ? .white : .secondary)
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .background(isSelected ? Color.purple : Color(.secondarySystemGroupedBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 24)
    }

    private var currentIcon: String {
        switch steps[currentIndex].kind {
        case .hero(_, _, let icon, _),
             .singleSelect(_, _, _, let icon),
             .habitPicker(_, _, _, let icon),
             .reminderTime(_, _, let icon),
             .notificationsPrompt(_, _, let icon),
             .planReady(_, _, let icon):
            return icon
        }
    }

    private var ctaTitle: String {
        if case .hero(_, _, _, let cta) = steps[currentIndex].kind {
            return cta
        }
        return "Continue"
    }

    private func advance() {
        hapticTrigger.toggle()
        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
            if currentIndex < steps.count - 1 {
                currentIndex += 1
            }
        }
    }

    private func createStarterHabit() async {
        let starter = Habit(
            habitName: selectedHabitName,
            habitStartedAt: Date(),
            category: .personal,
            habitFrequency: .daily,
            isCompletedToday: false,
            reminderEnabled: notificationsGranted,
            reminderTime: reminderTime,
            isFavorite: true
        )
        modelContext.insert(starter)
        try? modelContext.save()

        if notificationsGranted {
            await NotificationScheduler.scheduleDailyHabitReminder(
                id: "habit.\(selectedHabitName)",
                habitName: selectedHabitName,
                at: reminderTime
            )
        }
    }
}
