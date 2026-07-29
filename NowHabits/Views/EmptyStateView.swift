//
//  EmptyStateView.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 07/07/26.
//



import SwiftUI

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    var body: some View {
        
        
        ContentUnavailableView(title, systemImage: icon, description: Text(message))
    }
}

