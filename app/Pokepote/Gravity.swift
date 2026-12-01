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
    private var lastTick = Date()

    init(window: NSWindow) {
        self.window = window
    }

    var isFlying: Bool { flight != nil }

    func launch(velocity: CGVector, now: Date) {
        guard let screen = screenUnderWindow() else { return }
        usableArea = screen.visibleFrame
        flight = Flight(position: window.frame.origin, velocity: velocity)
        lastTick = now
    }

    func cancel() {
        flight = nil
    }

    /// Moves the window one step; true on the step it lands, which ends the flight.
    /// `sprite`: the visible sprite inside the window now, which sets the floor.
    func advance(now: Date, sprite: CGRect) -> Bool {
        guard var flight else { return false }
        // The window is the truth: a resize mid-flight changes its size, its silhouette and its spot.
        flight.position = window.frame.origin
        let area = FlightArea(usableArea: usableArea, windowSize: window.frame.size, spriteInWindow: sprite)
        flight.advance(by: min(now.timeIntervalSince(lastTick), Self.maxStep), in: area)
        lastTick = now
        window.setFrameOrigin(flight.position)
        self.flight = flight.landed ? nil : flight
        return flight.landed
    }

    /// True when the window stands on the floor of the screen it is on.
    func isOnFloor(sprite: CGRect) -> Bool {
        guard let screen = screenUnderWindow() else { return true }
        let area = FlightArea(usableArea: screen.visibleFrame, windowSize: window.frame.size, spriteInWindow: sprite)
        return abs(window.frame.minY - area.floor) < 0.5
    }

    /// The screen holding most of the window, worked out from its frame: `window.screen` can be nil
    /// while the window is not shown (at launch, or hidden from the menu bar window).
    private func screenUnderWindow() -> NSScreen? {
        let frame = window.frame
        let best = NSScreen.screens.max { a, b in
            let x = a.frame.intersection(frame), y = b.frame.intersection(frame)
            return x.width * x.height < y.width * y.height
        }
        guard let best, !best.frame.intersection(frame).isNull else { return NSScreen.main }
        return best
    }
}
