import CoreGraphics

/// Whether a remembered window position is still worth using: the window's middle is on one of the screens.
/// The middle, not the corner: a pet standing on the floor has its window's corner below the usable area.
public enum RememberedPosition {
    /// `screens`: the screens' full frames.
    public static func isOnScreen(origin: CGPoint, windowSize: CGSize, screens: [CGRect]) -> Bool {
        let middle = CGPoint(x: origin.x + windowSize.width / 2, y: origin.y + windowSize.height / 2)
        return screens.contains { $0.contains(middle) }
    }
}
