import Cocoa
import SwiftUI

final class FloatingIslandWindow: NSPanel {
    @MainActor
    init(appState: AppState) {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 220, height: 44),
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: false
        )

        level = .floating
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        ignoresMouseEvents = true

        let hostingView = NSHostingView(rootView: FloatingIslandView(appState: appState))
        contentView = hostingView

        positionAtTopCenter()
    }

    private func positionAtTopCenter() {
        guard let screen = NSScreen.main else { return }
        let screenFrame = screen.frame
        let x = screenFrame.midX - frame.width / 2
        let y = screenFrame.maxY - 60
        setFrameOrigin(NSPoint(x: x, y: y))
    }
}
