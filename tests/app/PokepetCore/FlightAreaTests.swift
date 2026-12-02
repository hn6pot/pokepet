import CoreGraphics
import Testing
@testable import PokepetCore

@Test("le sol est à la hauteur de la position par défaut")
func floorIsAtTheDefaultPlacementHeight() {
    let area = FlightArea(
        usableArea: CGRect(x: 0, y: 80, width: 1440, height: 800), windowSize: CGSize(width: 100, height: 120),
        spriteInWindow: CGRect(x: 10, y: 6, width: 60, height: 50))
    #expect(area.minX == 0)
    #expect(area.maxX == 1340)
    #expect(area.floor == CGFloat(80 + 47 - 6))
    #expect(area.ceiling == 760)
}

@Test("le plafond n'est jamais sous le sol")
func ceilingIsNeverBelowTheFloor() {
    let area = FlightArea(
        usableArea: CGRect(x: 0, y: 0, width: 500, height: 100), windowSize: CGSize(width: 100, height: 120),
        spriteInWindow: CGRect(x: 10, y: 6, width: 60, height: 50))
    #expect(area.ceiling == area.floor)
}
