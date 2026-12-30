//
//  SettingsView.swift
//  NowHabits
//

import SwiftUI
import StoreKit
import SwiftData

struct SettingsView: View {
    @State private var storeManager = StoreKitManager.shared
    @State private var trialManager = TrialAccessManager.shared
    @State private var themeManager = ThemeManager.shared
    @State private var authManager = AuthManager.shared
    @State private var showingPaywall: Bool = false
    
    
    // AppStorage State Properties
    @AppStorage("user_profile_name") private var userName: String = "User Name"
    @AppStorage("user_profile_email") private var userEmail: String = "username@nowhabits.app"
    @AppStorage("app_theme_mode") private var selectedTheme: AppTheme = .system
    @AppStorage("enable_haptics") private var enableHaptics: Bool = true
    @AppStorage("enable_daily_reminder") private var enableDailyReminder: Bool = true
    @AppStorage("daily_reminder_timestamp") private var reminderTimestamp: Double = Date().timeIntervalSince1970
    @AppStorage("sound_effects_enabled") private var enableSoundEffects: Bool = true
    
    
    @State private var showingEditProfile: Bool = false
    @State private var showingClearDataAlert: Bool = false
    @State private var showingSignOutAlert: Bool = false
    @Environment(\.requestReview) private var requestReview
    @Environment(\.modelContext) private var modelContext
    
    @Query private var habits: [Habit]

    private var activeAccent: Color {
        themeManager.activePrimaryAccent(for: storeManager.effectiveTier)
    }

    private var reminderDateBinding: Binding<Date> {
        Binding(
            get: { Date(timeIntervalSince1970: reminderTimestamp) },
            set: { newDate in
                reminderTimestamp = newDate.timeIntervalSince1970
                if enableDailyReminder {
                    Task {
                        await NotificationScheduler.scheduleDailyHabitReminder(
                            id: "nowhabits.daily.checkin",
                            habitName: "Your Daily Habits",
                            at: newDate
                        )
                    }
                }
            }
        )
    }

    var body: some View {
        NavigationStack {
            List {
                // Section 1: User Profile Header
                Section {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(colors: [activeAccent, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 60, height: 60)
                            
                            Text(getInitials(name: userName))
                                .font(.title3.weight(.bold))
                                .foregroundStyle(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(userName)
                                    .font(.headline)
                                
                                if storeManager.effectiveTier != .free {
                                    Text(storeManager.effectiveTier.displayName.uppercased())
                                        .font(.system(size: 10, weight: .bold))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(LinearGradient(colors: [activeAccent, .orange], startPoint: .leading, endPoint: .trailing))
                                        .foregroundStyle(.white)
                                        .clipShape(Capsule())
                                }
                            }
                            
                            Text(userEmail)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        
                        Spacer()
                        
                        Button {
                            showingEditProfile = true
                        } label: {
                            Image(systemName: "pencil.circle.fill")
                                .font(.title2)
                                .foregroundStyle(activeAccent)
                        }
                    }
                    .padding(.vertical, 4)
                }

                // Section 2: Membership & Subscription
                Section("Subscription") {
                    HStack {
                        Label {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Membership Status")
                                    .font(.body)
                                Text(membershipStatusText)
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        } icon: {
                            Image(systemName: storeManager.effectiveTier.icon)
                                .foregroundStyle(storeManager.effectiveTier.accentColor)
                        }

                        Spacer()

                        Button {
                            showingPaywall = true
                        } label: {
                            Text(storeManager.isSubscribed ? "Plans" : "Upgrade")
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(storeManager.isSubscribed ? Color.primary : Color.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 6)
                                .background(storeManager.isSubscribed ? Color(.tertiarySystemFill) : activeAccent)
                                .clipShape(Capsule())
                        }
                    }

                    if let timeline = trialManager.trialTimeline {
                        NavigationLink {
                            TrialTimelineView(timeline: timeline)
                        } label: {
                            Label("Trial Timeline", systemImage: "calendar.badge.clock")
                                .foregroundStyle(.primary)
                        }
                    }
                }

                // Section 3: Exclusive Theme Studio
                Section {
                    if storeManager.effectiveTier.canUseCustomTheme {
                        Toggle(isOn: $themeManager.isCustomThemeEnabled) {
                            Label("Custom Color Theme", systemImage: "swatchpalette.fill")
                        }

                        if themeManager.isCustomThemeEnabled {
                            ColorPicker("Primary Accent Color", selection: Binding(
                                get: { Color.fromHex(themeManager.customAccentHex) ?? .purple },
                                set: { themeManager.customAccentHex = $0.toHexString() }
                            ))

                            ColorPicker("Secondary Glow Color", selection: Binding(
                                get: { Color.fromHex(themeManager.customSecondaryHex) ?? .indigo },
                                set: { themeManager.customSecondaryHex = $0.toHexString() }
                            ))
                        }
                    } else {
                        Button {
                            showingPaywall = true
                        } label: {
                            HStack {
                                Label("Custom Color Theme & Banners", systemImage: "lock.fill")
                                    .foregroundStyle(.primary)
                                Spacer()
                                Text("EXCLUSIVE")
                                    .font(.system(size: 10, weight: .black))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(Color.orange.opacity(0.18), in: Capsule())
                                    .foregroundStyle(.orange)
                            }
                        }
                    }
                } header: {
                    Text("Exclusive Studio")
                } footer: {
                    Text("Exclusive members can customize app colors and habit card banners. Reverting to Free or Pro restores default styling.")
                }

                // Section 4: Preferences & Dark Mode
                Section("Preferences") {
                    Picker(selection: $selectedTheme) {
                        ForEach(AppTheme.allCases) { theme in
                            Text(theme.rawValue).tag(theme)
                        }
                    } label: {
                        Label("Appearance", systemImage: "paintpalette.fill")
                            .foregroundStyle(activeAccent)
                    }

                    Toggle(isOn: $enableHaptics) {
                        Label("Haptic Feedback", systemImage: "hand.tap.fill")
                            .foregroundStyle(activeAccent)
                    }

                    Toggle(isOn: $enableSoundEffects) {
                        Label("Sound Effects", systemImage: "speaker.wave.2.fill")
                            .foregroundStyle(activeAccent)
                    }
                }

                // Section 5: Notifications & Reminders
                Section("Notifications") {
                    Toggle(isOn: $enableDailyReminder) {
                        Label("Daily Check-In Reminder", systemImage: "bell.badge.fill")
                            .foregroundStyle(activeAccent)
                    }
                    .onChange(of: enableDailyReminder) { _, isEnabled in
                        Task {
                            if isEnabled {
                                _ = await NotificationScheduler.requestPermission()
                                await NotificationScheduler.scheduleDailyHabitReminder(
                                    id: "nowhabits.daily.checkin",
                                    habitName: "Your Daily Habits",
                                    at: reminderDateBinding.wrappedValue
                                )
                            } else {
                                NotificationScheduler.cancelReminder(id: "nowhabits.daily.checkin")
                            }
                        }
                    }

                    if enableDailyReminder {
                        DatePicker(selection: reminderDateBinding, displayedComponents: .hourAndMinute) {
                            Label("Reminder Time", systemImage: "clock.fill")
                                .foregroundStyle(activeAccent)
                        }
                    }
                }

                // Section 6: Data Management & Privacy
                Section("Data & Privacy") {
                    Button(role: .destructive) {
                        showingClearDataAlert = true
                    } label: {
                        Label("Clear Completion History", systemImage: "trash.fill")
                            .foregroundStyle(.red)
                    }

                    Button(role: .destructive) {
                        showingSignOutAlert = true
                    } label: {
                        Label("Sign Out", systemImage: "arrow.backward.square.fill")
                            .foregroundStyle(.red)
                    }
                }

                // Section 7: Support & Community
                Section("Support & Community") {
                    Button {
                        requestReview()
                    } label: {
                        Label("Rate NowHabits", systemImage: "star.fill")
                            .foregroundStyle(.yellow)
                    }

                    Link(destination: URL(string: "https://github.com/ShreyansYadav/NowHabits/blob/main/privacy.html")!) {
                        Label("Privacy Policy", systemImage: "hand.raised.fill")
                            .foregroundStyle(.primary)
                    }

                    Link(destination: URL(string: "https://github.com/ShreyansYadav/NowHabits/blob/main/terms.html")!) {
                        Label("Terms of Service", systemImage: "doc.text.fill")
                            .foregroundStyle(.primary)
                    }
                }

                // Section 8: App Info Footer
                Section {
                    HStack {
                        Spacer()
                        VStack(spacing: 4) {
                            Text("NowHabits v1.0.0")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Text("Built for peak consistency")
                                .font(.caption2)
                                .foregroundStyle(.tertiary)
                        }
                        Spacer()
                    }
                    .listRowBackground(Color.clear)
                }
            }
            .navigationTitle("Settings")
            .sheet(isPresented: $showingEditProfile) {
                EditProfileSheet(userName: $userName, userEmail: $userEmail)
            }
            .sheet(isPresented: $showingPaywall) {
                PaywallView(storeKit: storeManager)
            }
            .alert("Clear Data", isPresented: $showingClearDataAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) { for habit in habits {
                    habit.completionHistory.removeAll()
                    habit.completedDays = 0
                    habit.progress = 0
                    habit.isCompletedToday = false
                    
                }
                    UserLevelManager.shared.currentStreak = 0
                    UserLevelManager.shared.totalXP = 0
                    UserLevelManager.shared.currentLevel = 1
                    
                    try? modelContext.save()
                }
            } message: {
                Text("Are you sure you want to reset your completion history? This action cannot be undone.")
            }
            .alert("Sign Out", isPresented: $showingSignOutAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Sign Out", role: .destructive) {
                    authManager.signOut()
                }
            } message: {
                Text("You'll need to sign in with Apple again to access your account.")
            }
        }
    }

    private var membershipStatusText: String {
        if let paid = storeManager.paidTier {
            return "NowHabits \(paid.displayName) Active"
        }

        if trialManager.isTrialActive, let endDate = trialManager.trialTimeline?.endDate {
            return "7-day Pro trial active until \(endDate.formatted(.dateTime.month(.abbreviated).day().year()))"
        }

        return "NowHabits Free Plan (up to 5 habits)"
    }

    private func getInitials(name: String) -> String {
        let components = name.components(separatedBy: " ")
        let initials = components.compactMap { $0.first }.prefix(2)
        return String(initials).uppercased()
    }
}

private struct EditProfileSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Binding var userName: String
    @Binding var userEmail: String

    var body: some View {
        NavigationStack {
            Form {
                Section("Profile Details") {
                    TextField("Full Name", text: $userName)
                    TextField("Email Address", text: $userEmail)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                }
            }
            .navigationTitle("Edit Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                        .font(.headline)
                }
            }
        }
    }
}
