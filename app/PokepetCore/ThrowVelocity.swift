import CoreGraphics
import Foundation

/// One position of the mouse during a drag, in screen coordinates, with its time in seconds.
public struct MouseSample: Equatable, Sendable {
    public let time: TimeInterval
    public let point: CGPoint

    public init(time: TimeInterval, point: CGPoint) {
        self.time = time
        self.point = point
    }
}

/// How fast the pet leaves the hand: three quarters of the mouse's speed over the last tenth of a second
/// before the release, so a throw is not too jumpy. A mouse held still before letting go throws nothing.
public enum ThrowVelocity {
    public static let window: TimeInterval = 0.1
    /// The share of the mouse's speed the pet keeps.
    public static let strength: CGFloat = 0.75
    /// Points per second.
    public static let maxSpeed: CGFloat = 2200

    public static func estimate(_ samples: [MouseSample], releasedAt: TimeInterval) -> CGVector {
        let recent = samples.filter { $0.time >= releasedAt - window }
        guard let first = recent.first, let last = recent.last, last.time > first.time else { return .zero }
        let duration = CGFloat(last.time - first.time) / strength
        let velocity = CGVector(dx: (last.point.x - first.point.x) / duration, dy: (last.point.y - first.point.y) / duration)
        let speed = hypot(velocity.dx, velocity.dy)
        guard speed > maxSpeed else { return velocity }
        return CGVector(dx: velocity.dx * maxSpeed / speed, dy: velocity.dy * maxSpeed / speed)
    }
}
