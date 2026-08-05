//
//  SharedContainer.swift
//  NowHabits
//
//  Created by Shreyans Yadav on 04/08/26.
//

//  SharedContainer.swift
//  NowHabits

import Foundation
import SwiftData

struct SharedContainer {
    static let shared: ModelContainer = {
        let schema = Schema([Habit.self])
        
        let modelConfiguration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            groupContainer: .identifier("group.com.yourname.NowHabits") // 👈 Replace with your exact App Group ID
        )

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create shared ModelContainer: \(error)")
        }
    }()
}  
