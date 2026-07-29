//
//  ContributionGrid.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 08/07/26.
//

import SwiftUI

struct ContributionGrid: View {
    let completedDays: Int
    let habitName: String // Used to mathematically vary the shading pattern per habit
    let activeColor: Color
    let totalSquares: Int = 28 // 4 weeks of tracking blocks (7 columns x 4 rows)
    
    // Grid configuration for 4 fixed rows
    private let rows = Array(repeating: GridItem(.fixed(8), spacing: 3), count: 4)
    
    var body: some View {
        HStack(spacing: 4) {
            LazyHGrid(rows: rows, spacing: 3) {
                ForEach(0..<totalSquares, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 1.5)
                        .fill(boxColor(for: index))
                        .frame(width: 8, height: 8)
                }
            }
        }
    }
    
    // Generates a unique color opacity signature depending on the text length of the habit
    private func boxColor(for index: Int) -> Color {
        if index < completedDays {
            // Mix the index with the unique character count to distribute shades unpredictably
            let varianceModifier = (habitName.count + index) % 4
            switch varianceModifier {
            case 0: return activeColor.opacity(1.0)
            case 1: return activeColor.opacity(0.75)
            case 2: return activeColor.opacity(0.5)
            default: return activeColor.opacity(0.25)
            }
        } else {
            return Color.secondary.opacity(0.12)
        }
    }
}

#Preview {
    VStack(spacing: 12) {
        ContributionGrid(completedDays: 14, habitName: "iOS Coding", activeColor: .blue)
        ContributionGrid(completedDays: 14, habitName: "Python Practice", activeColor: .blue)
    }
    .padding()
}
