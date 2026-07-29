//
//  GlassCard.swift
//  NowHabits
//
//  Created by Shreyans Yadav on [Current Date].
//

import SwiftUI

/// A reusable glassmorphic container that provides background blur, borders, and effects.
struct GlassCard<Content: View>: View {
    var content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        VStack(spacing: 0) {
            content
        }
        .padding()
        // 1. Soft material blur for the background
        .background(.ultraThinMaterial)
        .cornerRadius(20)
        // 2. Subtle overlay for definition and glass reflection
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    LinearGradient(
                        colors: [.white.opacity(0.15), .clear, .white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        // 3. Very subtle drop shadow
        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)
    }
}
