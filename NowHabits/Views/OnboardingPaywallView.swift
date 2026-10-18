//  OnboardingPaywallView.swift
//  NowHabits

import SwiftUI

struct OnboardingPaywallView: View {
    @Binding var isOnboardingCompleted: Bool
    @State private var trialManager = TrialAccessManager.shared
    @State private var isStartingTrial = false
    @State private var showingTimeline = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(.systemGroupedBackground), Color.purple.opacity(0.08)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                VStack(spacing: 12) {
                    ZStack {
                        Circle()
                            .fill(Color.purple.opacity(0.15))
                            .frame(width: 80, height: 80)

                        Image(systemName: "flame.fill")
                            .font(.system(size: 38))
                            .foregroundStyle(Color.purple.gradient)
                    }

                    Text("Build a Habit That Sticks")
                        .font(.system(size: 26, weight: .black, design: .rounded))
                        .multilineTextAlignment(.center)

                    Text("Most people quit a habit by day 3. NowHabits users with a 7-day streak stick with it 4x longer.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                }

                VStack(spacing: 16) {
                    OnboardingFeatureRow(icon: "flame.fill", title: "Loss-Proof Your Streak", description: "Don't let one skipped day erase weeks of progress.")
                    OnboardingFeatureRow(icon: "person.2.fill", title: "You're Not Doing This Alone", description: "Join a leaderboard of people building habits right now.")
                    OnboardingFeatureRow(icon: "chart.line.uptrend.xyaxis", title: "See Your Proof", description: "Visual streaks make progress impossible to ignore — and hard to quit.")
                }
                .padding(20)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24))
                .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)
                .padding(.horizontal)

                Spacer()

                VStack(spacing: 14) {
                    Button {
                        Task {
                            isStartingTrial = true
                            await trialManager.startFreeTrial()
                            isStartingTrial = false
                            showingTimeline = true
                        }
                    } label: {
                        HStack {
                            if isStartingTrial {
                                ProgressView()
                                    .tint(.white)
                            } else {
                                Text("Start My 7-Day Streak")
                                    .font(.system(size: 17, weight: .bold, design: .rounded))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.purple.gradient)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                        .shadow(color: Color.purple.opacity(0.3), radius: 8, x: 0, y: 4)
                    }
                    .disabled(isStartingTrial)

                    Text("Free for 7 days. Cancel anytime — no card required today.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 20)
            }
        }
        .fullScreenCover(isPresented: $showingTimeline) {
            if let timeline = trialManager.trialTimeline {
                TrialTimelineView(timeline: timeline, showsContinueButton: true) {
                    showingTimeline = false
                    isOnboardingCompleted = true
                }
            }
        }
    }
}

struct OnboardingFeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.purple)
                .frame(width: 40, height: 40)
                .background(Color.purple.opacity(0.12), in: RoundedRectangle(cornerRadius: 12))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))

                Text(description)
                    .font(.system(size: 12))
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }
}

#Preview {
    OnboardingPaywallView(isOnboardingCompleted: .constant(false))
}
