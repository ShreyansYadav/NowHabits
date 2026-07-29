//
//  GlowingRing.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 09/07/26.
//

import SwiftUI

struct GlowingRing: View {
    let progress: Double
    var lineWidth: CGFloat = 16
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.primary.opacity(0.06), lineWidth: lineWidth)
            
            Circle()
                .trim(from: 0.0, to: CGFloat(min(progress, 1.0)))
                .stroke(
                    LinearGradient(colors: [.cyan, .purple, .indigo], startPoint: .topLeading, endPoint: .bottomTrailing),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            
            Circle()
                .trim(from: 0.0, to: CGFloat(min(progress, 1.0)))
                .stroke(
                    LinearGradient(colors: [.cyan, .purple], startPoint: .topLeading, endPoint: .bottomTrailing),
                    style: StrokeStyle(lineWidth: lineWidth + 2, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .blur(radius: 6)
                .opacity(0.25)
            
            Text(progress.formatted(.percent.precision(.fractionLength(0))))
                .font(.system(.title, design: .rounded, weight: .bold))
        }
    }
}

#Preview {
    GlowingRing(progress: 0.75, lineWidth: 16)
        .padding(40)
}
