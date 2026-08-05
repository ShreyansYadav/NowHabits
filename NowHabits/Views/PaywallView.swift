//  PaywallView.swift
//  NowHabits

import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var storeManager = StoreKitManager.shared
    @State private var isPurchasing = false

    var body: some View {
        ZStack {
            // Light Background Gradient
            LinearGradient(
                colors: [Color(.systemGroupedBackground), Color.purple.opacity(0.08)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    
                    // Close Button
                    HStack {
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .padding(.horizontal)

                    // Hero Header
                    VStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(Color.purple.opacity(0.15))
                                .frame(width: 70, height: 70)

                            Image(systemName: "sparkles")
                                .font(.system(size: 32))
                                .foregroundStyle(Color.purple.gradient)
                        }

                        Text("NowHabits PRO")
                            .font(.system(size: 28, weight: .black, design: .rounded))

                        Text("Unlock your full potential and build lifelong habits without limits.")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }

                    // Feature Matrix
                    VStack(spacing: 14) {
                        PaywallFeatureRow(icon: "infinity", title: "Unlimited Habits", description: "Create as many habits as you want.")
                        PaywallFeatureRow(icon: "flame.fill", title: "Streak Freeze Protection", description: "Never lose your hard-earned streaks again.")
                        PaywallFeatureRow(icon: "chart.line.uptrend.xyaxis", title: "Advanced Analytics", description: "Detailed monthly progress & completion heatmaps.")
                        PaywallFeatureRow(icon: "paintpalette.fill", title: "Custom Themes & App Icons", description: "Personalize your app look and feeling.")
                    }
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 24))
                    .shadow(color: Color.black.opacity(0.03), radius: 8, x: 0, y: 3)

                    // Product Cards
                    VStack(spacing: 12) {
                        ForEach(storeManager.products.filter { $0.type == .autoRenewable }, id: \.id) { product in
                            Button {
                                Task {
                                    isPurchasing = true
                                    let success = (try? await storeManager.purchase(product)) ?? false
                                    isPurchasing = false
                                    if success { dismiss() }
                                }
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(product.displayName)
                                            .font(.system(size: 16, weight: .bold, design: .rounded))
                                            .foregroundStyle(Color.primary)

                                        Text(product.description)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }

                                    Spacer()

                                    Text(product.displayPrice)
                                        .font(.system(size: 18, weight: .black, design: .rounded))
                                        .foregroundStyle(Color.purple)
                                }
                                .padding(16)
                                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 18)
                                        .stroke(Color.purple.opacity(0.3), lineWidth: 1.5)
                                )
                            }
                            .buttonStyle(.plain)
                            .disabled(isPurchasing)
                        }
                    }

                    // Restore & Terms
                    Button("Restore Purchases") {
                        Task {
                            await storeManager.updateSubscriptionStatus()
                        }
                    }
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .padding(.top, 8)
                }
                .padding()
            }
        }
    }
}

struct PaywallFeatureRow: View {
    let icon: String
    let title: String
    let description: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Color.purple)
                .frame(width: 36, height: 36)
                .background(Color.purple.opacity(0.12), in: RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .bold, design: .rounded))

                Text(description)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }
}
