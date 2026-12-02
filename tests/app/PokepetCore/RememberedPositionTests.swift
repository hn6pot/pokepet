import CoreGraphics
import Testing
@testable import PokepetCore

private let screen = CGRect(x: 0, y: 0, width: 1728, height: 1117)
private let window = CGSize(width: 178, height: 228)

@Test("une position posée sur le sol, sous la zone utile, est gardée")
func aGroundedPositionBelowTheUsableAreaIsKept() {
    #expect(RememberedPosition.isOnScreen(origin: CGPoint(x: 700, y: -35), windowSize: window, screens: [screen]))
}

@Test("une position hors de tous les écrans est oubliée")
func aPositionOffEveryScreenIsForgotten() {
    #expect(!RememberedPosition.isOnScreen(origin: CGPoint(x: 5000, y: 200), windowSize: window, screens: [screen]))
}

@Test("une position sur un second écran est gardée")
func aPositionOnASecondScreenIsKept() {
    let second = CGRect(x: 1728, y: 0, width: 1920, height: 1080)
    #expect(RememberedPosition.isOnScreen(origin: CGPoint(x: 2500, y: 100), windowSize: window, screens: [screen, second]))
}
