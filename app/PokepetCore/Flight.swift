import CoreGraphics
import Foundation

/// The pet in the air: it falls, bounces off the walls, the ceiling and the floor, each time a little slower,
/// and lands once a floor bounce would be too small to see.
public struct Flight: Equatable, Sendable {
    /// Points per second squared: a screen's height in less than a second.
    public static let gravity: CGFloat = 2500
    /// The share of the speed kept off a wall or the ceiling.
    public static let wallBounce: CGFloat = 0.6
    /// The share of the vertical speed kept off the floor.
    public static let floorBounce: CGFloat = 0.4
    /// The share of the horizontal speed kept at each floor bounce.
    public static let groundFriction: CGFloat = 0.7
    /// Below this speed (points per second) after a floor bounce, it lands.
    public static let restSpeed: CGFloat = 150

    /// The window's bottom-left corner.
    public var position: CGPoint
    /// Points per second.
    public var velocity: CGVector
    public private(set) var landed = false

    public init(position: CGPoint, velocity: CGVector) {
        self.position = position
        self.velocity = velocity
    }

    public mutating func advance(by dt: TimeInterval, in area: FlightArea) {
        guard !landed else { return }
        let dt = CGFloat(dt)
        velocity.dy -= Self.gravity * dt
        position.x += velocity.dx * dt
        position.y += velocity.dy * dt
        if position.x < area.minX {
            position.x = area.minX
            velocity.dx = abs(velocity.dx) * Self.wallBounce
        } else if position.x > area.maxX {
            position.x = area.maxX
            velocity.dx = -abs(velocity.dx) * Self.wallBounce
        }
        if position.y > area.ceiling {
            position.y = area.ceiling
            velocity.dy = -abs(velocity.dy) * Self.wallBounce
        }
        if position.y <= area.floor {
            position.y = area.floor
            // Thrown upward from below the floor (over the Dock): it just rises, nothing to bounce on.
            guard velocity.dy < 0 else { return }
            let rebound = abs(velocity.dy) * Self.floorBounce
            if rebound < Self.restSpeed {
                velocity = .zero
                landed = true
            } else {
                velocity.dy = rebound
                velocity.dx *= Self.groundFriction
            }
        }
    }
}
