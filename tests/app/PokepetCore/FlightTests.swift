import CoreGraphics
import Foundation
import Testing
@testable import PokepetCore

private let area = FlightArea(minX: 0, maxX: 1000, floor: 50, ceiling: 800)
private let frame: TimeInterval = 1.0 / 60

/// Advances until it lands, at most `limit` frames; returns the frames used.
@discardableResult
private func flyUntilLanded(_ flight: inout Flight, limit: Int = 600) -> Int {
    for count in 1...limit {
        flight.advance(by: frame, in: area)
        if flight.landed { return count }
    }
    return limit
}

@Test("lâché sans élan, il tombe droit et se pose")
func droppedWithoutThrowFallsStraightAndLands() {
    var flight = Flight(position: CGPoint(x: 100, y: 600), velocity: .zero)
    flyUntilLanded(&flight)
    #expect(flight.landed)
    #expect(flight.position == CGPoint(x: 100, y: 50))
}

@Test("il ne sort jamais de la zone")
func neverLeavesTheArea() {
    let launches: [CGVector] = [-3000, 0, 3000].flatMap { dx in [-3000, -1000, 1000, 3000].map { CGVector(dx: dx, dy: $0) } }
    for velocity in launches {
        var flight = Flight(position: CGPoint(x: 500, y: 400), velocity: velocity)
        for _ in 0..<600 {
            flight.advance(by: frame, in: area)
            #expect((0...1000).contains(flight.position.x))
            #expect((50...800).contains(flight.position.y))
        }
    }
}

@Test("un mur le renvoie, plus lentement")
func aWallSendsItBackSlower() {
    var flight = Flight(position: CGPoint(x: 995, y: 400), velocity: CGVector(dx: 1000, dy: 0))
    flight.advance(by: frame, in: area)
    #expect(flight.position.x <= 1000)
    #expect(flight.velocity.dx == -600)
}

@Test("le plafond le renvoie vers le bas")
func theCeilingSendsItDown() {
    var flight = Flight(position: CGPoint(x: 500, y: 795), velocity: CGVector(dx: 0, dy: 3000))
    flight.advance(by: frame, in: area)
    #expect(flight.position.y <= 800)
    #expect(flight.velocity.dy < 0)
}

@Test("les rebonds sur le sol rapetissent, puis il s'arrête")
func floorBouncesShrinkThenItStops() {
    var flight = Flight(position: CGPoint(x: 500, y: 800), velocity: CGVector(dx: 400, dy: 0))
    var bounces: [CGVector] = []
    for _ in 0..<180 {
        let wasFalling = flight.velocity.dy < 0
        flight.advance(by: frame, in: area)
        if wasFalling && flight.velocity.dy > 0 { bounces.append(flight.velocity) }
        if flight.landed { break }
    }
    #expect(flight.landed)
    #expect(bounces.count >= 2)
    for (earlier, later) in zip(bounces, bounces.dropFirst()) {
        #expect(later.dy < earlier.dy)
        #expect(abs(later.dx) < abs(earlier.dx))
    }
}

@Test("posé, il ne bouge plus")
func onceLandedItStaysPut() {
    var flight = Flight(position: CGPoint(x: 300, y: 400), velocity: .zero)
    flyUntilLanded(&flight)
    let resting = flight.position
    for _ in 0..<60 { flight.advance(by: frame, in: area) }
    #expect(flight.position == resting)
}

@Test("un grand pas de temps ne le fait pas traverser le sol")
func aHugeTimeStepNeverCrossesTheFloor() {
    var flight = Flight(position: CGPoint(x: 500, y: 600), velocity: CGVector(dx: 200, dy: 0))
    flight.advance(by: 5, in: area)
    #expect(flight.position.y == 50)
    #expect((0...1000).contains(flight.position.x))
}

@Test("parti hors de l'écran, il y revient")
func startingOutsideComesBackIn() {
    var flight = Flight(position: CGPoint(x: 1100, y: 900), velocity: .zero)
    flight.advance(by: frame, in: area)
    #expect(flight.position.x <= 1000)
    #expect(flight.position.y <= 800)
}

@Test("lancé vers le haut depuis sous le sol, il s'envole sans être freiné")
func thrownUpFromBelowTheFloorFliesFreely() {
    var flight = Flight(position: CGPoint(x: 500, y: 20), velocity: CGVector(dx: 500, dy: 1000))
    flight.advance(by: frame, in: area)
    #expect(!flight.landed)
    #expect(flight.position.y == 50)
    #expect(flight.velocity.dy > 900)
    #expect(flight.velocity.dx == 500)
}
