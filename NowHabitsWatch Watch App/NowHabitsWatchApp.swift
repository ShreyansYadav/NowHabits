//  NowHabitsWatchApp.swift
//  NowHabitsWatch

import SwiftUI
import SwiftData

@main
struct NowHabitsWatchApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        // Attach SwiftData Habit model to watchOS root
        .modelContainer(for: Habit.self)
    }
}
