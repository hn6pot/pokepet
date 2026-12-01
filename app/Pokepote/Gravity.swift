import AppKit
import PokepetCore

/// Moves the companion's window along a `Flight`, on the screen where the flight began.
@MainActor
final class Gravity {
    /// After a stall (sleep, a long frame), the flight goes on from where it was instead of jumping.
    private static let maxStep: TimeInterval = 1.0 / 20

    private let window: NSWindow
    private var flight: Flight?
    private var usableArea = CGRect.zero
    private var sprite = CGRect.zero
    private var lastTick = Date()

    init(window: NSWindow) {
        self.window = window
    }

    var isFlying: Bool { flight != nil }

    /// `sprite`: the visible sprite inside the window, which sets the floor.
    func launch(velocity: CGVector, sprite: CGRect, now: Date) {
        guard let screen = window.screen ?? NSScreen.main else { return }
        usableArea = screen.visibleFrame
        self.sprite = sprite
        flight = Flight(position: window.frame.origin, velocity: velocity)
        lastTick = now
    }

    func cancel() {
        flight = nil
    }

    /// Moves the window one step; true on the step it lands, which ends the flight.
    func advance(now: Date) -> Bool {
        guard var flight else { return false }
        // The area follows the window's size, which a resize can change mid-flight.
        let area = FlightArea(usableArea: usableArea, windowSize: window.frame.size, spriteInWindow: sprite)
        flight.advance(by: min(now.timeIntervalSince(lastTick), Self.maxStep), in: area)
        lastTick = now
        window.setFrameOrigin(flight.position)
        self.flight = flight.landed ? nil : flight
        return flight.landed
    }

    /// True when the window stands on the floor of the screen it is on.
    func isOnFloor(sprite: CGRect) -> Bool {
        guard let screen = window.screen ?? NSScreen.main else { return true }
        let area = FlightArea(usableArea: screen.visibleFrame, windowSize: window.frame.size, spriteInWindow: sprite)
        return abs(window.frame.minY - area.floor) < 0.5
    }
}
