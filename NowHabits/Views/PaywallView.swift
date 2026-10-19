import SwiftUI
import StoreKit

struct PaywallView: View {
    @ObservedObject var storeKit: StoreKitManager
    @State private var selectedTier: SubscriptionTier = .executive
    @State private var selectedPeriod: BillingPeriod = .annual
    @State private var isPurchasing = false
    @State private var appeared = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                header
                periodPicker

                VStack(spacing: 14) {
                    ForEach(Array(SubscriptionTier.allCases.enumerated()), id: \.element) { index, tier in
                        TierCard(
                            tier: tier,
                            priceText: priceText(for: tier),
                            hasTrial: product(for: tier)?.subscription?.introductoryOffer != nil,
                            isSelected: tier == selectedTier
                        )
                        .onTapGesture {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.8)) { selectedTier = tier }
                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        }
                        .opacity(appeared ? 1 : 0)
                        .offset(y: appeared ? 0 : 24)
                        .animation(.spring(response: 0.5, dampingFraction: 0.8).delay(Double(index) * 0.08), value: appeared)
                    }
                }
                .padding(.horizontal, 20)

                purchaseButton

                Button("Restore purchases") {
                    Task { await storeKit.restorePurchases() }
                }
                .font(.footnote)
                .foregroundColor(PauseTheme.textSecondary)

                Text("Subscriptions renew automatically until cancelled at least 24 hours before the period ends. Manage or cancel any time in your Apple ID settings.")
                    .font(.caption2)
                    .foregroundColor(PauseTheme.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            .padding(.vertical, 28)
        }
        .background(Color.white.ignoresSafeArea())
        .task {
            if storeKit.products.isEmpty { await storeKit.loadProducts() }
        }
        .onAppear { appeared = true }
        .alert("Purchase issue", isPresented: errorBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(storeKit.purchaseError ?? "")
        }
    }

    private var header: some View {
        VStack(spacing: 10) {
            Image(systemName: "pause.circle.fill")
                .font(.system(size: 52))
                .foregroundColor(PauseTheme.primaryAccent)
            Text("Choose your Pause")
                .font(.system(size: 30, weight: .bold))
            Text("Pick the plan that fits how far you want to take it.")
                .font(.subheadline)
                .foregroundColor(PauseTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
    }

    private var periodPicker: some View {
        Picker("Billing period", selection: $selectedPeriod) {
            ForEach(BillingPeriod.allCases) { period in
                Text(periodLabel(period)).tag(period)
            }
        }
        .pickerStyle(.segmented)
        .padding(.horizontal, 40)
    }

    private var purchaseButton: some View {
        Button {
            Task {
                isPurchasing = true
                await storeKit.purchase(tier: selectedTier, period: selectedPeriod)
                isPurchasing = false
            }
        } label: {
            Group {
                if isPurchasing {
                    ProgressView().tint(.white)
                } else {
                    Text("Continue with \(selectedTier.displayName)")
                        .font(.headline)
                }
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(PauseTheme.primaryAccent)
            .cornerRadius(16)
        }
        .disabled(isPurchasing || product(for: selectedTier) == nil)
        .opacity(product(for: selectedTier) == nil ? 0.5 : 1)
        .padding(.horizontal, 20)
    }

    private func product(for tier: SubscriptionTier) -> Product? {
        storeKit.product(for: tier, period: selectedPeriod)
    }

    private func priceText(for tier: SubscriptionTier) -> String {
        guard let product = product(for: tier) else { return "…" }
        return "\(product.displayPrice)/\(selectedPeriod == .monthly ? "mo" : "yr")"
    }

    private func periodLabel(_ period: BillingPeriod) -> String {
        guard period == .annual,
              let best = SubscriptionTier.allCases.compactMap({ storeKit.annualSavingsPercent(for: $0) }).max()
        else { return period.label }
        return "Annual · save \(best)%"
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { storeKit.purchaseError != nil },
            set: { if !$0 { storeKit.purchaseError = nil } }
        )
    }
}

private struct TierCard: View {
    let tier: SubscriptionTier
    let priceText: String
    let hasTrial: Bool
    let isSelected: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                Image(systemName: tier.icon)
                    .font(.title3)
                    .foregroundColor(tier.accentColor)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 8) {
                        Text("Pause \(tier.displayName)")
                            .font(.headline)
                        if let badge = tier.badge {
                            Text(badge)
                                .font(.system(size: 9, weight: .bold))
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(tier.accentColor.opacity(0.2))
                                .clipShape(Capsule())
                        }
                    }
                    if hasTrial {
                        Text("Free trial included")
                            .font(.caption)
                            .foregroundColor(PauseTheme.textSecondary)
                    }
                }
                Spacer()
                Text(priceText)
                    .font(.headline)
            }

            VStack(alignment: .leading, spacing: 6) {
                ForEach(tier.features, id: \.self) { feature in
                    Label(feature, systemImage: "checkmark")
                        .font(.caption)
                        .foregroundColor(PauseTheme.textSecondary)
                }
            }
        }
        .padding(16)
        .background(isSelected ? tier.accentColor.opacity(0.08) : PauseTheme.cardBackground)
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(isSelected ? tier.accentColor : Color.clear, lineWidth: 2)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .scaleEffect(isSelected ? 1.02 : 1)
    }
}
