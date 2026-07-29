import SwiftUI

struct HamsterMascotView: View {
    var isCelebrating: Bool = false
    var mood: String = "Happy"
    
    @State private var bounceOffset: CGFloat = 0
    @State private var earWiggle: Double = 0
    
    var body: some View {
        ZStack {
            // Shadow
            Ellipse()
                .fill(Color.black.opacity(0.12))
                .frame(width: 140, height: 24)
                .offset(y: 85)
                .scaleEffect(isCelebrating ? 0.8 : 1.0)
            
            // Hamster Body Base
            ZStack {
                // Ears
                HStack(spacing: 70) {
                    // Left Ear
                    Circle()
                        .fill(Color(red: 0.98, green: 0.65, blue: 0.55))
                        .frame(width: 32, height: 32)
                        .overlay(Circle().fill(Color(red: 0.98, green: 0.80, blue: 0.75)).frame(width: 18, height: 18))
                        .rotationEffect(.degrees(-15 + earWiggle))
                    
                    // Right Ear
                    Circle()
                        .fill(Color(red: 0.98, green: 0.65, blue: 0.55))
                        .frame(width: 32, height: 32)
                        .overlay(Circle().fill(Color(red: 0.98, green: 0.80, blue: 0.75)).frame(width: 18, height: 18))
                        .rotationEffect(.degrees(15 - earWiggle))
                }
                .offset(y: -65)
                
                // Main Body (Peach / Orange Gradient)
                RoundedRectangle(cornerRadius: 65)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color(red: 0.99, green: 0.75, blue: 0.60),
                                Color(red: 0.96, green: 0.58, blue: 0.45)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 150, height: 160)
                
                // Cream Belly Patch
                Ellipse()
                    .fill(Color(red: 0.99, green: 0.95, blue: 0.88))
                    .frame(width: 100, height: 105)
                    .offset(y: 20)
                
                // Eyes & Cheek Blushes
                VStack(spacing: 6) {
                    HStack(spacing: 42) {
                        // Left Eye with catchlight
                        Circle()
                            .fill(Color.black)
                            .frame(width: 18, height: 18)
                            .overlay(Circle().fill(Color.white).frame(width: 6, height: 6).offset(x: -3, y: -3))
                        
                        // Right Eye with catchlight
                        Circle()
                            .fill(Color.black)
                            .frame(width: 18, height: 18)
                            .overlay(Circle().fill(Color.white).frame(width: 6, height: 6).offset(x: -3, y: -3))
                    }
                    
                    // Blushes
                    HStack(spacing: 58) {
                        Circle()
                            .fill(Color.red.opacity(0.35))
                            .frame(width: 18, height: 12)
                        Circle()
                            .fill(Color.red.opacity(0.35))
                            .frame(width: 18, height: 12)
                    }
                    .offset(y: -4)
                    
                    // Tiny Nose & Mouth
                    VStack(spacing: 1) {
                        Triangle()
                            .fill(Color(red: 0.8, green: 0.35, blue: 0.35))
                            .frame(width: 10, height: 7)
                            .rotationEffect(.degrees(180))
                        
                        Text("w")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(Color.black.opacity(0.75))
                            .offset(y: -5)
                    }
                }
                .offset(y: -20)
                
                // Cute Tiny Paws
                HStack(spacing: 45) {
                    Circle()
                        .fill(Color(red: 0.99, green: 0.90, blue: 0.85))
                        .frame(width: 22, height: 18)
                    Circle()
                        .fill(Color(red: 0.99, green: 0.90, blue: 0.85))
                        .frame(width: 22, height: 18)
                }
                .offset(y: 35)
            }
            .offset(y: bounceOffset)
        }
        .onChange(of: isCelebrating) { _, newValue in
            if newValue {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.5)) {
                    bounceOffset = -35
                    earWiggle = 12
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        bounceOffset = 0
                        earWiggle = 0
                    }
                }
            }
        }
    }
}

// Helper Triangle Shape for Nose
struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}
