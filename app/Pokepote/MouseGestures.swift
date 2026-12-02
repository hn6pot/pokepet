import AppKit
import PokepetCore

/// Turns the mouse into actions: dragging moves (and, with gravity, throws), the wheel changes the size,
/// a click opens the waiting conversation (or makes the companion hop), a right click opens the menu.
@MainActor
final class MouseGestures {
    private let window: NSWindow
    private unowned let view: SpriteView
    private unowned let loops: Loops
    private var start = CGPoint.zero
    private var origin = CGPoint.zero
    private var hasDragged = false
    /// The mouse's last positions during the drag, to measure the throw.
    private var samples: [MouseSample] = []

    init(window: NSWindow, view: SpriteView, loops: Loops) {
        self.window = window
        self.view = view
        self.loops = loops
    }

    func press() {
        start = NSEvent.mouseLocation
        origin = window.frame.origin
        hasDragged = false
        samples = []
        loops.dragging = true
    }

    func drag() {
        let mouse = NSEvent.mouseLocation
        let dx = mouse.x - start.x, dy = mouse.y - start.y
        // Less than 3 points: it is still a shaky click.
        if hypot(dx, dy) > 3 { hasDragged = true }
        if hasDragged { window.setFrameOrigin(CGPoint(x: origin.x + dx, y: origin.y + dy)) }
        let now = ProcessInfo.processInfo.systemUptime
        samples.append(MouseSample(time: now, point: mouse))
        samples.removeAll { $0.time < now - 2 * ThrowVelocity.window }
    }

    func release() {
        loops.dragging = false
        let velocity = hasDragged ? ThrowVelocity.estimate(samples, releasedAt: ProcessInfo.processInfo.systemUptime) : .zero
        loops.released(dragged: hasDragged, velocity: velocity)
    }

    func scroll(_ delta: CGFloat) {
        guard delta != 0 else { return }
        loops.changeSize(factor: 1 + Double(delta) * 0.01)
    }

    func rightClick(_ event: NSEvent) {
        guard let appearance = loops.appearance else { return }
        let menu = ContextMenu.build(
            appearance: appearance,
            anotherPokemon: { [weak loops] in loops?.anotherPokemon() },
            defaultPosition: { [weak loops] in loops?.defaultPosition() },
            normalSize: { [weak loops] in loops?.normalSize() })
        NSMenu.popUpContextMenu(menu, with: event, for: view)
    }
}
