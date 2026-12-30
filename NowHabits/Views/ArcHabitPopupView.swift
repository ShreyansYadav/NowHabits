import SwiftUI

struct ArcHabitPopupView: View {
    @Binding var isPresented: Bool
    let habitName: String
    let streakCount: Int
    var streakUnit: String = "DAY"
    
    // Internal Animation States
    @State private var animateItems = false
    @State private var scribbleProgress: CGFloat = 0
    @State private var flameScale: CGFloat = 1.0
    
    var body: some View {
        ZStack {
            // 1. FULL SCREEN DIM & BLUR
            Color.black.opacity(0.8)
                .background(.ultraThinMaterial)
                .ignoresSafeArea()
                .onTapGesture { dismiss() }

            // 2. ANIMATED CONFETTI PARTICLES
            if animateItems {
                ConfettiCannon()
                    .allowsHitTesting(false)
            }

            // 3. THE CELEBRATION CARD
            VStack(spacing: 25) {
                
                // ANIMATED FLAME
                ZStack {
                    Circle()
                        .fill(Color.orange.opacity(0.2))
                        .frame(width: 100, height: 100)
                        .scaleEffect(animateItems ? 1.2 : 0.8)
                    
                    Image(systemName: "flame.fill")
                        .font(.system(size: 70))
                        .foregroundStyle(.linearGradient(colors: [.yellow, .orange, .red], startPoint: .top, endPoint: .bottom))
                        .scaleEffect(flameScale)
                        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: flameScale)
                }
                .padding(.top, 10)

                // HABIT NAME WITH SCRIBBLE CHECK
                VStack(spacing: 8) {
                    Text("HABIT COMPLETED")
                        .font(.system(size: 12, weight: .black))
                        .kerning(2)
                        .foregroundStyle(.white.opacity(0.6))
                    
                    ZStack(alignment: .center) {
                        Text(habitName)
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .minimumScaleFactor(0.65)
                        
                        // Scribble Line that draws itself
                        ScribbleLineShape()
                            .trim(from: 0, to: scribbleProgress)
                            .stroke(Color.black.opacity(0.75), lineWidth: 4)
                            .frame(height: 12)
                            .offset(y: 2)
                    }
                }

                // STREAK COUNTER
                HStack(alignment: .lastTextBaseline, spacing: 5) {
                    Text("\(streakCount)")
                        .font(.system(size: 80, weight: .black, design: .rounded))
                        .foregroundColor(.white)
                        .contentTransition(.numericText())
                    
                    Text("\(streakUnit) STREAK")
                        .font(.system(size: 16, weight: .heavy))
                        .foregroundColor(.white.opacity(0.8))
                }
                .scaleEffect(animateItems ? 1.0 : 0.5)
                .opacity(animateItems ? 1 : 0)

                // CONTINUE BUTTON
                Button(action: dismiss) {
                    Text("CONTINUE")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(.orange)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 18)
                        .background(RoundedRectangle(cornerRadius: 20).fill(.white))
                        .shadow(radius: 10, y: 5)
                }
                .padding(.top, 10)
            }
            .padding(32)
            .background(
                RoundedRectangle(cornerRadius: 40)
                    .fill(LinearGradient(colors: [Color.orange, Color(red: 0.9, green: 0.2, blue: 0.0)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay(
                        RoundedRectangle(cornerRadius: 40)
                            .stroke(.white.opacity(0.2), lineWidth: 1)
                    )
            )
            .frame(maxWidth: 350)
            .padding(.horizontal, 20)
            .scaleEffect(animateItems ? 1.0 : 0.8)
            .opacity(animateItems ? 1 : 0)
            .rotation3DEffect(.degrees(animateItems ? 0 : 10), axis: (x: 1, y: 0, z: 0))
        }
        .onAppear {
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                animateItems = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                withAnimation(.easeInOut(duration: 0.6)) {
                    scribbleProgress = 1.0
                }
                flameScale = 1.15
            }
        }
    }
    
    private func dismiss() {
        withAnimation(.easeIn(duration: 0.2)) {
            isPresented = false
        }
    }
}

// MARK: - Animated Confetti Subview
struct ConfettiCannon: View {
    private let colors: [Color] = [.yellow, .orange, .white, .pink, .mint]

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                guard size.width > 0, size.height > 0 else { return }
                
                for i in 0..<35 {
                    let seed = Double(i)
                    let speed = 120.0 + (seed.truncatingRemainder(dividingBy: 5)) * 35.0
                    let xBase = (seed * 67.3).truncatingRemainder(dividingBy: size.width)
                    let sway = sin(time * 2.5 + seed) * 18.0
                    let x = xBase + sway
                    let y = (seed * 43.0 + time * speed).truncatingRemainder(dividingBy: size.height + 40) - 20
                    
                    let particleSize = 7.0 + (seed.truncatingRemainder(dividingBy: 4)) * 2.0
                    let rect = CGRect(x: x, y: y, width: particleSize, height: particleSize)
                    let color = colors[i % colors.count].opacity(0.85)
                    
                    context.fill(Path(ellipseIn: rect), with: .color(color))
                }
            }
        }
        .ignoresSafeArea()
    }
}

#Preview {
    ArcHabitPopupView(isPresented: .constant(true), habitName: "Morning Run", streakCount: 12)
}
