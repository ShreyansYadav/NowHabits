import SwiftUI

enum OnboardingPalette {
    static let background = Color(red: 247/255, green: 243/255, blue: 234/255)
    static let softCard = Color(red: 238/255, green: 231/255, blue: 219/255)
    static let elevatedCard = Color(red: 255/255, green: 252/255, blue: 247/255)
    static let border = Color(red: 226/255, green: 217/255, blue: 203/255)
    static let primaryText = Color(red: 39/255, green: 36/255, blue: 31/255)
    static let secondaryText = Color(red: 129/255, green: 121/255, blue: 111/255)
    static let olive = Color(red: 117/255, green: 128/255, blue: 91/255)
    static let terracotta = Color(red: 196/255, green: 123/255, blue: 89/255)
    static let deepBrown = Color(red: 73/255, green: 61/255, blue: 49/255)
}

extension View {
    func editorialHeadline() -> some View {
        self
            .font(.system(.largeTitle, design: .serif, weight: .regular))
            .foregroundStyle(OnboardingPalette.primaryText)
            .fixedSize(horizontal: false, vertical: true)
    }

    func editorialSubheadline() -> some View {
        self
            .font(.system(.subheadline, design: .default, weight: .regular))
            .foregroundStyle(OnboardingPalette.secondaryText)
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
    }
}

struct OnboardingHeaderBar: View {
    let currentStep: Int
    let totalSteps: Int
    let canGoBack: Bool
    let onBack: () -> Void

    private var progress: Double {
        guard totalSteps > 0 else { return 0 }
        return Double(currentStep) / Double(totalSteps)
    }

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                if canGoBack {
                    Button(action: onBack) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 14, weight: .semibold))
                            Text("Back")
                                .font(.subheadline.weight(.medium))
                        }
                        .foregroundStyle(OnboardingPalette.deepBrown)
                        .padding(.vertical, 6)
                        .padding(.horizontal, 10)
                        .background(OnboardingPalette.softCard, in: Capsule())
                    }
                } else {
                    Spacer().frame(height: 32)
                }

                Spacer()

                Text("Step \(currentStep) of \(totalSteps)")
                    .font(.caption.weight(.medium))
                    .foregroundStyle(OnboardingPalette.secondaryText)
                    .monospacedDigit()
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(OnboardingPalette.border).frame(height: 4)
                    Capsule().fill(OnboardingPalette.olive)
                        .frame(width: max(12, geo.size.width * progress), height: 4)
                        .animation(.easeInOut(duration: 0.3), value: progress)
                }
            }
            .frame(height: 4)
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
    }
}

struct OnboardingPrimaryButton: View {
    let title: String
    var isDisabled: Bool = false
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if isLoading {
                    ProgressView().tint(OnboardingPalette.elevatedCard)
                } else {
                    Text(title).font(.system(.body, design: .default, weight: .semibold))
                    Image(systemName: "arrow.right").font(.system(size: 14, weight: .semibold))
                }
            }
            .foregroundStyle(OnboardingPalette.elevatedCard)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 17)
            .background(Capsule().fill(isDisabled ? OnboardingPalette.secondaryText.opacity(0.45) : OnboardingPalette.olive))
            .shadow(color: OnboardingPalette.deepBrown.opacity(isDisabled ? 0 : 0.12), radius: 8, x: 0, y: 4)
        }
        .disabled(isDisabled || isLoading)
    }
}

struct SwipeConfirmButton: View {
    let title: String
    @Binding var isConfirmed: Bool
    let onConfirm: () -> Void

    @State private var offset: CGFloat = 0
    private let buttonWidth: CGFloat = 290
    private let knobSize: CGFloat = 52

    var body: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(OnboardingPalette.softCard)
                .frame(width: buttonWidth, height: knobSize)
                .overlay(
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(OnboardingPalette.secondaryText)
                )

            Capsule()
                .fill(OnboardingPalette.olive)
                .frame(width: max(knobSize, offset + knobSize), height: knobSize)

            HStack {
                ZStack {
                    Circle()
                        .fill(.white)
                        .frame(width: knobSize - 6, height: knobSize - 6)
                        .shadow(radius: 2)

                    Image(systemName: "arrow.right")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(OnboardingPalette.deepBrown)
                }
                .offset(x: 3)
                .gesture(
                    DragGesture()
                        .onChanged { value in
                            if value.translation.width > 0 && value.translation.width <= (buttonWidth - knobSize) {
                                offset = value.translation.width
                            }
                        }
                        .onEnded { value in
                            if offset > (buttonWidth - knobSize) * 0.75 {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    offset = buttonWidth - knobSize
                                    isConfirmed = true
                                }
                                onConfirm()
                            } else {
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                    offset = 0
                                    isConfirmed = false
                                }
                            }
                        }
                )
                Spacer()
            }
            .frame(width: buttonWidth, height: knobSize)
        }
        .frame(width: buttonWidth, height: knobSize)
        .clipShape(Capsule())
        .overlay(Capsule().stroke(OnboardingPalette.border, lineWidth: 1))
    }
}

struct OnboardingOptionCard: View {
    let title: String
    var subtitle: String? = nil
    let symbol: String
    var accentTint: Color = OnboardingPalette.olive
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundStyle(isSelected ? OnboardingPalette.elevatedCard : accentTint)
                    .frame(width: 38, height: 38)
                    .background(RoundedRectangle(cornerRadius: 11).fill(isSelected ? OnboardingPalette.olive : OnboardingPalette.softCard))

                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(.system(.subheadline, design: .default, weight: .medium)).foregroundStyle(OnboardingPalette.primaryText)
                    if let subtitle {
                        Text(subtitle).font(.caption).foregroundStyle(OnboardingPalette.secondaryText)
                    }
                }
                Spacer(minLength: 8)

                ZStack {
                    Circle().stroke(isSelected ? OnboardingPalette.olive : OnboardingPalette.border, lineWidth: 1.5).frame(width: 22, height: 22)
                    if isSelected {
                        Circle().fill(OnboardingPalette.olive).frame(width: 22, height: 22)
                        Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(.white)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(RoundedRectangle(cornerRadius: 16).fill(isSelected ? OnboardingPalette.softCard : OnboardingPalette.elevatedCard))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(isSelected ? OnboardingPalette.olive : OnboardingPalette.border, lineWidth: isSelected ? 1.5 : 1))
        }
    }
}

struct EditorialLandscapeIllustration: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack(alignment: .bottom) {
                Circle().fill(RadialGradient(colors: [OnboardingPalette.terracotta.opacity(0.35), OnboardingPalette.terracotta.opacity(0.05)], center: .center, startRadius: 8, endRadius: w * 0.35))
                    .frame(width: w * 0.55, height: w * 0.55).offset(y: -h * 0.15)
                Path { path in
                    path.move(to: CGPoint(x: 0, y: h))
                    path.addLine(to: CGPoint(x: 0, y: h * 0.55))
                    path.addQuadCurve(to: CGPoint(x: w, y: h * 0.45), control: CGPoint(x: w * 0.45, y: h * 0.32))
                    path.addLine(to: CGPoint(x: w, y: h))
                    path.closeSubpath()
                }.fill(OnboardingPalette.olive.opacity(0.22))
            }
        }
    }
}
