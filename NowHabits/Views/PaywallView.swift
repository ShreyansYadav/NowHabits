import SwiftUI
import StoreKit

struct PaywallView: View {
    @Environment(\.dismiss) private var dismiss
    var storeKit: StoreKitManager
    @State private var selectedTier: SubscriptionTier = .pro
    @State private var selectedPeriod: BillingPeriod = .annual
    @State private var isPurchasing = false
    @State private var appeared = false
    @State private var selectionFeedback = false
    @Namespace private var periodNamespace

    private var paidTiers: [SubscriptionTier] { [.pro, .exclusive] }

    var body: some View {
        ZStack {
            Color(.systemGroupedBackground).ignoresSafeArea()

            // Ambient gradient glow
            Circle()
                .fill(selectedTier.accentColor.opacity(0.16))
                .frame(width: 340, height: 340)
                .blur(radius: 70)
                .offset(x: 90, y: -220)
                .animation(.easeInOut(duration: 0.45), value: selectedTier)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Top close bar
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
                    .padding(.horizontal, 20)

                    header
                    periodPicker

                    VStack(spacing: 14) {
                        ForEach(Array(paidTiers.enumerated()), id: \.element) { index, tier in
                            NowHabitsTierCard(
                                tier: tier,
                                priceText: priceText(for: tier),
                                hasTrial: product(for: tier)?.subscription?.introductoryOffer != nil,
                                isSelected: tier == selectedTier
                            )
                            .onTapGesture {
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                                    selectedTier = tier
                                }
                                selectionFeedback.toggle()
                            }
                            .opacity(appeared ? 1 : 0)
                            .offset(y: appeared ? 0 : 20)
                            .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.08), value: appeared)
                        }
                    }
                    .padding(.horizontal, 20)

                    // Free tier comparison pill
                    freeTierSummaryCard
                        .padding(.horizontal, 20)

                    purchaseButton

                    HStack(spacing: 20) {
                        Button("Restore Purchases") {
                            Task { await storeKit.restorePurchases() }
                        }
                        .font(.footnote.weight(.medium))
                        .foregroundStyle(.secondary)

                        Button("Continue with Free") {
                            dismiss()
                        }
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.secondary)
                    }

                    Text("Subscriptions renew automatically until cancelled at least 24 hours before the period ends. Manage or cancel anytime in your Apple ID settings.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }
                .padding(.vertical, 16)
            }
        }
        .sensoryFeedback(.selection, trigger: selectionFeedback)
        .task {
            if storeKit.products.isEmpty { await storeKit.loadProducts() }
        }
        .onAppear { appeared = true }
        .alert("Purchase Issue", isPresented: errorBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(storeKit.purchaseError ?? "")
        }
    }

    private var header: some View {
        VStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(selectedTier.accentColor.opacity(0.15))
                    .frame(width: 72, height: 72)
                Image(systemName: selectedTier.icon)
                    .font(.system(size: 34, weight: .bold))
                    .foregroundStyle(selectedTier.accentColor.gradient)
                    .contentTransition(.symbolEffect(.replace))
            }

            Text("Upgrade NowHabits")
                .font(.system(size: 30, weight: .black, design: .rounded))

            Text("Unlock unlimited habits, XP multipliers, and Exclusive custom themes & banners.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
        }
    }

    private var periodPicker: some View {
        HStack(spacing: 6) {
            ForEach(BillingPeriod.allCases) { period in
                let isSelected = selectedPeriod == period
                Button {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
                        selectedPeriod = period
                    }
                    selectionFeedback.toggle()
                } label: {
                    Text(periodLabel(period))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(isSelected ? .white : .primary)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(selectedTier.accentColor.gradient)
                                    .matchedGeometryEffect(id: "PERIOD_PILL", in: periodNamespace)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(5)
        .background(Color(.secondarySystemGroupedBackground), in: Capsule())
        .padding(.horizontal, 32)
    }

    private var freeTierSummaryCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("NowHabits Free", systemImage: "checkmark.circle")
                    .font(.subheadline.weight(.bold))
                Spacer()
                Text("$0 / forever")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.secondary)
            }
            Text("Includes up to 3 habits, daily streaks, dark mode, and global leaderboard.")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground).opacity(0.7), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var purchaseButton: some View {
        Button {
            Task {
                isPurchasing = true
                let success = await storeKit.purchase(tier: selectedTier, period: selectedPeriod)
                isPurchasing = false
                if success { dismiss() }
            }
        } label: {
            Group {
                if isPurchasing {
                    ProgressView().tint(.white)
                } else {
                    Text("Continue with \(selectedTier.displayName)")
                        .font(.headline.weight(.bold))
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(selectedTier.accentColor.gradient)
            .clipShape(Capsule())
            .shadow(color: selectedTier.accentColor.opacity(0.35), radius: 10, x: 0, y: 5)
        }
        .disabled(isPurchasing || product(for: selectedTier) == nil)
        .opacity(product(for: selectedTier) == nil ? 0.55 : 1)
        .padding(.horizontal, 20)
    }

    private func product(for tier: SubscriptionTier) -> Product? {
        storeKit.product(for: tier, period: selectedPeriod)
    }

    private func priceText(for tier: SubscriptionTier) -> String {
        guard let product = product(for: tier) else { return "—" }
        return "\(product.displayPrice)/\(selectedPeriod == .monthly ? "mo" : "yr")"
    }

    private func periodLabel(_ period: BillingPeriod) -> String {
        guard period == .annual,
              let best = paidTiers.compactMap({ storeKit.annualSavingsPercent(for: $0) }).max()
        else { return period.label }
        return "Annual · Save \(best)%"
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { storeKit.purchaseError != nil },
            set: { if !$0 { storeKit.purchaseError = nil } }
        )
    }
}

private struct NowHabitsTierCard: View {
    let tier: SubscriptionTier
    let priceText: String
    let hasTrial: Bool
    let isSelected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Image(systemName: tier.icon)
                    .font(.title3)
                    .foregroundStyle(tier.accentColor)
                    .frame(width: 36, height: 36)
                    .background(tier.accentColor.opacity(0.14), in: RoundedRectangle(cornerRadius: 10))

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text("NowHabits \(tier.displayName)")
                            .font(.headline.weight(.bold))
                        if let badge = tier.badge {
                            Text(badge)
                                .font(.system(size: 9, weight: .black))
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .background(tier.accentColor.opacity(0.2))
                                .foregroundStyle(tier.accentColor)
                                .clipShape(Capsule())
                        }
                    }
                    if hasTrial {
                        Text("7-day free trial included")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                Spacer()
                Text(priceText)
                    .font(.headline.weight(.heavy))
            }

            VStack(alignment: .leading, spacing: 7) {
                ForEach(tier.features, id: \.self) { feature in
                    Label(feature, systemImage: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundStyle(.primary.opacity(0.85))
                }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(isSelected ? tier.accentColor.opacity(0.10) : Color(.secondarySystemGroupedBackground))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(isSelected ? tier.accentColor : Color.primary.opacity(0.06), lineWidth: isSelected ? 2 : 1)
        )
        .scaleEffect(isSelected ? 1.02 : 1.0)
    }
}
