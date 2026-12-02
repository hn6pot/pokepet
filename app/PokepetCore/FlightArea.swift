import CoreGraphics

/// Where a flight happens: the bounds of the window's bottom-left corner on one screen.
/// The walls and the ceiling are the screen's usable area; the floor is the default placement's height,
/// so the pet lands where « Position par défaut » would put it.
public struct FlightArea: Equatable, Sendable {
    public let minX: CGFloat
    public let maxX: CGFloat
    public let floor: CGFloat
    public let ceiling: CGFloat
}

extension FlightArea {
    /// `usableArea`: the screen's visible frame; `spriteInWindow`: the visible sprite inside the window.
    public init(usableArea: CGRect, windowSize: CGSize, spriteInWindow: CGRect) {
        let floor = DefaultPlacement.origin(usableArea: usableArea, spriteInWindow: spriteInWindow).y
        self.init(
            minX: usableArea.minX, maxX: usableArea.maxX - windowSize.width, floor: floor,
            ceiling: max(usableArea.maxY - windowSize.height, floor))
    }
}
