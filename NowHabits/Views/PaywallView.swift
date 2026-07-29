import SwiftUI

struct PaywallView: View {
    @ObservedObject var subscriptionVM: SubscriptionViewModel
    @Binding var isPaywallPresented: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VStack(spacing: 12) {
                        ZStack {
                            Circle().fill(.purple.opacity(0.12)).frame(width: 96, height: 96)
                            Circle().fill(.orange.opacity(0.18)).frame(width: 72, height: 72)
                        }
                        Text("Upgrade your habit world")
                            .font(.title2.weight(.bold))
                        Text("Unlock richer animations, premium themes, and deeper insight.")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                    }

                    ForEach([SubscriptionTier.pro, SubscriptionTier.max], id: \.self) { tier in
                        Button {
                            if tier == .pro { subscriptionVM.purchasePro() } else { subscriptionVM.purchaseMax() }
                            isPaywallPresented = false
                        } label: {
                            VStack(alignment: .leading, spacing: 10) {
                                HStack {
                                    Text(tier.displayName.capitalized)
                                        .font(.headline.weight(.bold))
                                    Spacer()
                                    Text(tier.setupFee)
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(.purple)
                                }
                                Text(tier.monthlyFee)
                                    .font(.caption.weight(.bold))
                                    .foregroundStyle(.secondary)
                                ForEach(tier.features, id: \.self) { feature in
                                    Label(feature, systemImage: "checkmark.circle.fill")
                                        .font(.subheadline)
                                        .foregroundStyle(.primary)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                            .background(.ultraThinMaterial)
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                        }
                        .buttonStyle(.plain)
                    }

                    Button("Start free trial") {
                        subscriptionVM.startFreeTrial()
                        isPaywallPresented = false
                    }
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(.purple)
                }
                .padding()
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Close") {
                        isPaywallPresented = false
                    }
                }
            }
        }
    }
}

#Preview {
    PaywallView(subscriptionVM: SubscriptionViewModel(), isPaywallPresented: .constant(false))
}
