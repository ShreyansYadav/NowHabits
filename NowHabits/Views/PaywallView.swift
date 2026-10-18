//  PaywallView.swift
//  NowHabits

import SwiftUI
import StoreKit

struct PaywallView: View {
    let allowsDismiss: Bool

    @Environment(\.dismiss) private var dismiss
    @State private var storeManager = StoreKitManager.shared
    @State private var isPurchasing = false
    @State private var selectedTier: SubscriptionTier = .gold

    init(allowsDismiss: Bool = true) {
        self.allowsDismiss = allowsDismiss
    }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(.systemGroupedBackground), Color.purple.opacity(0.08)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    if allowsDismiss {
                        HStack {
                            Spacer()
                            Button { dismiss() } label: {
                                Image(systemName: "xmark.circle.fill")
                                    .font(.title2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(.horizontal)
                    }

                    VStack(spacing: 8) {
                        Text("Choose Your Plan")
                            .font(.system(size: 26, weight: .black, design: .rounded))
                        Text("Pick the tier that matches your habit goals.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.top, allowsDismiss ? 0 : 20)

                    VStack(spacing: 14) {
                        ForEach(SubscriptionTier.allCases, id: \.self) { tier in
                            TierCard(
                                tier: tier,
                                isSelected: selectedTier == tier
                            ) {
                                selectedTier = tier
                            }
                        }
                    }
                    .padding(.horizontal)

                    Button {
                        Task {
                            isPurchasing = true
                            if let product = storeManager.products.first(where: { $0.id == selectedTier.productID }) {
                                let success = (try? await storeManager.purchase(product)) ?? false
                                if success { dismiss() }
                            }
                            isPurchasing = false
                        }
                    } label: {
                        HStack {
                            if isPurchasing {
                                ProgressView().tint(.white)
                            } else {
                                Text("Continue with \(selectedTier.displayName)")
                                    .font(.system(size: 17, weight: .bold, design: .rounded))
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(selectedTier.accentColor.gradient)
                        .foregroundStyle(.white)
                        .clipShape(Capsule())
                    }
                    .disabled(isPurchasing)
                    .padding(.horizontal)

                    Button("Restore Purchases") {
                        Task { await storeManager.restorePurchases() }
                    }
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
                    .padding(.top, 4)
                    .padding(.bottom, 16)
                }
                .padding(.vertical)
            }
        }
        .interactiveDismissDisabled(!allowsDismiss)
    }
}

private struct TierCard: View {
    let tier: SubscriptionTier
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: tier.icon)
                        .foregroundStyle(tier.accentColor)
                    Text(tier.displayName)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(.primary)

                    if let badge = tier.badge {
                        Text(badge)
                            .font(.system(size: 9, weight: .black))
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(tier.accentColor.opacity(0.18))
                            .foregroundStyle(tier.accentColor)
                            .clipShape(Capsule())
                    }

                    Spacer()

                    Text(tier.monthlyFee)
                        .font(.system(size: 16, weight: .black, design: .rounded))
                        .foregroundStyle(tier.accentColor)
                }

                ForEach(tier.features, id: \.self) { feature in
                    HStack(spacing: 6) {
                        Image(systemName: "checkmark")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(tier.accentColor)
                        Text(feature)
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(isSelected ? tier.accentColor : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}
