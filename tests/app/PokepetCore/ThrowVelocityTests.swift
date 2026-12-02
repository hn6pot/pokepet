import CoreGraphics
import Testing
@testable import PokepetCore

private func sample(_ time: Double, _ x: CGFloat, _ y: CGFloat) -> MouseSample {
    MouseSample(time: time, point: CGPoint(x: x, y: y))
}

@Test("l'élan est les trois quarts de la vitesse de la dernière dixième de seconde")
func throwIsTheLastTenthOfASecond() {
    let samples = [sample(0, 0, 0), sample(0.5, 0, 0), sample(0.55, 50, 10), sample(0.6, 100, 20)]
    let velocity = ThrowVelocity.estimate(samples, releasedAt: 0.6)
    #expect(abs(velocity.dx - 750) < 0.001)
    #expect(abs(velocity.dy - 150) < 0.001)
}

@Test("souris immobile avant le lâcher : pas d'élan")
func stillMouseBeforeReleaseGivesNoThrow() {
    let samples = [sample(0, 0, 0), sample(0.05, 80, 0)]
    #expect(ThrowVelocity.estimate(samples, releasedAt: 0.5) == .zero)
}

@Test("l'élan est plafonné")
func throwIsCapped() {
    let velocity = ThrowVelocity.estimate([sample(0, 0, 0), sample(0.1, 1000, 0)], releasedAt: 0.1)
    #expect(abs(velocity.dx - 2200) < 0.001)
    #expect(abs(velocity.dy) < 0.001)
}

@Test("un seul point : pas d'élan")
func oneSampleGivesNoThrow() {
    #expect(ThrowVelocity.estimate([sample(0.1, 5, 5)], releasedAt: 0.1) == .zero)
}
