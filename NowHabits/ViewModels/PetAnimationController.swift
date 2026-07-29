import Foundation
import SwiftUI

enum PetAnimationState: String, CaseIterable {
    case wink
    case blink
    case bounce
    case happyDance
    case backflip
    case fireGlow
    case sleepy
    case confettiJump
    case eatingTreat
    case spinLoop
    case waveHello
    case sparkleTwirl
    case zoomies
    case heartBurst
    case starShimmer
    case moonStretch
    case bubblePop
    case victoryPose
    case drumRoll
    case gardenBloom
    case rainbowSpin
    case whisperGlow
    case superJump
    case discoTwirl
    case cometDash
    case crystalChime
    case floatingRibbon
    case featherFloat
    case prismOrbit
    case solarRise
    case neonPulse
    case velvetBloom
    case turboSpin
    case moonWalk
    case cloudDrift
    case meteoroGlow
    case jellyBounce
    case flashCheer
    case auroraWave
    case turboKick
    case peppyLoop
    case glowStep
    case stardustBoogie
    case zenFloat
    case cosmicTwirl
    case candyPop
    case sparkleSprint
    case moonBeam
    case snuggleBurst
    case orbitDance
    case radiantBow

    var title: String {
        rawValue.capitalized
    }

    var accent: Color {
        switch self {
        case .fireGlow, .superJump, .turboSpin, .flashCheer, .sparkleSprint: return .orange
        case .auroraWave, .prismOrbit, .cosmicTwirl, .rainbowSpin: return .purple
        case .moonBeam, .zenFloat, .sleepy: return .blue
        default: return .pink
        }
    }
}

struct PetAnimationController {
    static func randomPositiveAnimation() -> PetAnimationState {
        PetAnimationState.allCases.randomElement() ?? .happyDance
    }
}
