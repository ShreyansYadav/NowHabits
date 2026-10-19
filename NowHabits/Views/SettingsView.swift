//
//  SettingsView.swift
//  NowHabits
//

import SwiftUI
import StoreKit

struct SettingsView: View {
    // MARK: - StoreKit Manager Integration
    @State private var storeManager = StoreKitManager.shared
    @State private var trialManager = TrialAccessManager.shared
    @State private var showingPaywall: Bool = false
    
    // MARK: - AppStorage State Properties
    @AppStorage("user_profile_name") private var userName: String = "Shreyans Yadav"
    @AppStorage("user_profile_email") private var userEmail: String = "shreyans@nowhabits.app"
    @AppStorage("app_theme_mode") private var selectedTheme: AppTheme = .system
    @AppStorage("enable_haptics") private var enableHaptics: Bool = true
    @AppStorage("enable_daily_reminder") private var enableDailyReminder: Bool = true
    @AppStorage("daily_reminder_time") private var reminderTime: Date = Date()
    @AppStorage("sound_effects_enabled") private var enableSoundEffects: Bool = true
    
    // MARK: - Local Sheets & Modals
    @State private var showingEditProfile: Bool = false
    @State private var showingExportAlert: Bool = false
    @State private var showingClearDataAlert: Bool = false
    @State private var showingSignOutAlert: Bool = false
    @State private var authManager = AuthManager.shared
    @Environment(\.requestReview) private var requestReview

    var body: some View {
        NavigationStack {
            List {
                // MARK: - Section 1: User Profile Header
                Section {
                    HStack(spacing: 16) {
                        ZStack {
                            Circle()
                                .fill(LinearGradient(colors: [.purple, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing))
                                .frame(width: 60, height: 60)
                            
                            Text(getInitials(name: userName))
                                .font(.title3.weight(.bold))
                                .foregroundStyle(.white)
                        }
                        
                        VStack(alignment: .leading, spacing: 4) {
                            HStack {
                                Text(userName)
                                    .font(.headline)
                                
                                if storeManager.isPremium {
                                    Text("PRO")
                                        .font(.system(size: 10, weight: .bold))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(LinearGradient(colors: [.purple, .orange], startPoint: .leading, endPoint: .trailing))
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
                                .foregroundStyle(.purple)
                        }
                    }
                    .padding(.vertical, 4)
                }

                // MARK: - Section 2: Membership & Subscription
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
                            Image(systemName: storeManager.isPremium ? "crown.fill" : "sparkles")
                                .foregroundStyle(storeManager.isPremium ? .yellow : .purple)
                        }

                        Spacer()

                        if storeManager.isPremium || trialManager.requiresPayment {
                            Button {
                                showingPaywall = true
                            } label: {
                                Text(storeManager.isPremium ? "Manage" : "Subscribe")
                                    .font(.subheadline.weight(.bold))
                                    .foregroundStyle(storeManager.isPremium ? Color.primary : Color.white)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 6)
                                    .background(storeManager.isPremium ? Color(.tertiarySystemFill) : Color.purple)
                                    .clipShape(Capsule())
                            }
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

                // MARK: - Section 3: App Experience & Customization
                Section("Preferences") {
                    // Theme Picker
                    Picker(selection: $selectedTheme) {
                        ForEach(AppTheme.allCases) { theme in
                            Text(theme.rawValue).tag(theme)
                        }
                    } label: {
                        Label("Appearance", systemImage: "paintpalette.fill")
                            .foregroundStyle(.purple)
                    }

                    // Haptic Feedback Switch
                    Toggle(isOn: $enableHaptics) {
                        Label("Haptic Feedback", systemImage: "hand.tap.fill")
                            .foregroundStyle(.purple)
                    }

                    // Sound Effects Switch
                    Toggle(isOn: $enableSoundEffects) {
                        Label("Sound Effects", systemImage: "speaker.wave.2.fill")
                            .foregroundStyle(.purple)
                    }
                }

                // MARK: - Section 4: Notifications & Reminders
                Section("Notifications") {
                    Toggle(isOn: $enableDailyReminder) {
                        Label("Daily Reminders", systemImage: "bell.badge.fill")
                            .foregroundStyle(.purple)
                    }

                    if enableDailyReminder {
                        DatePicker(selection: $reminderTime, displayedComponents: .hourAndMinute) {
                            Label("Reminder Time", systemImage: "clock.fill")
                                .foregroundStyle(.purple)
                        }
                    }
                }

                // MARK: - Section 5: Data Management & Backup
                Section("Data & Privacy") {
                    Button {
                        showingExportAlert = true
                    } label: {
                        Label("Export Habit Data (JSON)", systemImage: "square.and.arrow.up.fill")
                            .foregroundStyle(.primary)
                    }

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

                // MARK: - Section 6: Support & Feedback
                Section("Support & Community") {
                    Button {
                        requestReview()
                    } label: {
                        Label("Rate NowHabits", systemImage: "star.fill")
                            .foregroundStyle(.yellow)
                    }

                    Link(destination: URL(string: "https://nowhabits.app/privacy")!) {
                        Label("Privacy Policy", systemImage: "hand.raised.fill")
                            .foregroundStyle(.primary)
                    }

                    Link(destination: URL(string: "https://nowhabits.app/terms")!) {
                        Label("Terms of Service", systemImage: "doc.text.fill")
                            .foregroundStyle(.primary)
                    }
                }

                // MARK: - Section 7: App Info Footer
                Section {
                    HStack {
                        Spacer()
                        VStack(spacing: 4) {
                            Text("NowHabits v1.0.0")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Text("Made with ❤️ for peak consistency")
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
            .alert("Export Data", isPresented: $showingExportAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("Your habits log has been prepared for backup.")
            }
            .alert("Clear Data", isPresented: $showingClearDataAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    // Logic to clear user logs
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
        if storeManager.isPremium {
            return "NowHabits Pro Active"
        }

        if trialManager.isTrialActive, let endDate = trialManager.trialTimeline?.endDate {
            return "Free trial active until \(endDate.formatted(.dateTime.month(.abbreviated).day().year()))"
        }

        if trialManager.requiresPayment {
            return "Trial ended - payment required"
        }

        return "Free Plan"
    }

    // Helper: Generates user initials for profile image placeholder
    private func getInitials(name: String) -> String {
        let components = name.components(separatedBy: " ")
        let initials = components.compactMap { $0.first }.prefix(2)
        return String(initials).uppercased()
    }
}

// MARK: - Supporting Theme Enum
enum AppTheme: String, CaseIterable, Identifiable {
    case system = "System Default"
    case light = "Light"
    case dark = "Dark"

    var id: String { rawValue }
}

// MARK: - Edit Profile Sheet Subview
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
                    Button("Done") {
                        dismiss()
                    }
                    .font(.headline)
                }
            }
        }
    }
}

#Preview {
    SettingsView()
}
