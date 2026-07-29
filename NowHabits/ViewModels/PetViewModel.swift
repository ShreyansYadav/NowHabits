import Foundation
import SwiftUI
import Combine

@MainActor
final class PetViewModel: ObservableObject {
    @Published var pet: Pet = .mock()
    @Published var activeAnimation: PetAnimationState = .happyDance
    @Published var isCelebrating = false
    @Published var bannerMessage = ""
    @Published var selectedAccessory: PetAccessory
    @Published var selectedTheme: PetTheme

    init() {
        let basePet = Pet.mock()
        self.pet = basePet
        self.selectedAccessory = basePet.accessory
        self.selectedTheme = basePet.theme
    }

    func updatePetState(completedHabitsToday: Int, totalHabits: Int) {
        let ratio = totalHabits > 0 ? Double(completedHabitsToday) / Double(totalHabits) : 0
        if ratio >= 0.8 {
            pet.state = .happy
            pet.totalHappiness = min(100, pet.totalHappiness + 4)
            pet.mood = .radiant
        } else if ratio >= 0.5 {
            pet.state = .neutral
            pet.mood = .focused
        } else {
            pet.state = .sad
            pet.totalHappiness = max(0, pet.totalHappiness - 3)
            pet.mood = .curious
        }
    }

    func applyAccessory(_ accessory: PetAccessory) {
        pet.accessory = accessory
        selectedAccessory = accessory
    }

    func applyTheme(_ theme: PetTheme) {
        pet.theme = theme
        selectedTheme = theme
    }

    func reactToCompletion() {
        pet.experience = min(100, pet.experience + 8)
        if pet.experience >= 100 {
            pet.level += 1
            pet.experience = 0
        }
        pet.totalHappiness = min(100, pet.totalHappiness + 6)
        pet.state = .excited
        pet.mood = .playful
        pet.accessory = selectedAccessory
        pet.theme = selectedTheme
        activeAnimation = PetAnimationController.randomPositiveAnimation()
        isCelebrating = true
        bannerMessage = "\(activeAnimation.title) unlocked!"
    }

    func triggerAnimation(_ animation: PetAnimationState? = nil) {
        activeAnimation = animation ?? PetAnimationController.randomPositiveAnimation()
        isCelebrating = true
        bannerMessage = "\(activeAnimation.title)"
    }

    func resetCelebration() {
        isCelebrating = false
        bannerMessage = ""
    }
}
