import SwiftUI

struct ArcHabitPopupView: View {
    @Binding var isPresented: Bool
    let habitName: String
    let streakCount: Int
    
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

            // 2. CONFETTI PARTICLES (Duolingo Style)
            if animateItems {
                ConfettiCannon()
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
                    
                    ZStack(alignment: .leading) {
                        Text(habitName)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                        
                        // Scribble Line that draws itself
                        ScribbleLineShape()
                            .trim(from: 0, to: scribbleProgress)
                            .stroke(Color.black.opacity(0.7), lineWidth: 4)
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
                    
                    Text("DAY STREAK")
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
            .padding(40)
            .background(
                RoundedRectangle(cornerRadius: 40)
                    .fill(LinearGradient(colors: [Color.orange, Color(red: 0.9, green: 0.2, blue: 0.0)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    .overlay(
                        RoundedRectangle(cornerRadius: 40)
                            .stroke(.white.opacity(0.2), lineWidth: 1)
                    )
            )
            .frame(width: 350)
            .scaleEffect(animateItems ? 1.0 : 0.8)
            .opacity(animateItems ? 1 : 0)
            .rotation3DEffect(.degrees(animateItems ? 0 : 10), axis: (x: 1, y: 0, z: 0))
        }
        .onAppear {
            // Sequence the animations
            withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                animateItems = true
            }
            
            // Wait a beat, then draw the scribble check
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                withAnimation(.easeInOut(duration: 0.6)) {
                    scribbleProgress = 1.0
                }
                flameScale = 1.15 // Start the waver
            }
        }
    }
    
    private func dismiss() {
        withAnimation(.easeIn(duration: 0.2)) {
            isPresented = false
        }
    }
}

// MARK: - Creative Confetti Subview
struct ConfettiCannon: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                for i in 0...20 {
                    let x = size.width * (0.5 + 0.5 * cos(Double(i) * 0.5))
                    let y = size.height * (0.2 + 0.8 * sin(Double(i) * 0.2))
                    context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: 10, height: 10)), with: .color(.orange.opacity(0.3)))
                }
            }
        }
    }
}

#Preview {
    ArcHabitPopupView(isPresented: .constant(true), habitName: "Morning Run", streakCount: 12)
}
