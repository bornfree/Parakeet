import Cocoa
import Combine
import SwiftUI

final class FloatingIslandWindow: NSPanel {
    private var cancellable: AnyCancellable?

    @MainActor
    init(appState: AppState) {
        super.init(
            contentRect: NSRect(x: 0, y: 0, width: 220, height: 44),
            styleMask: [.nonactivatingPanel, .borderless],
            backing: .buffered,
            defer: false
        )

        level = .statusBar
        isOpaque = false
        backgroundColor = .clear
        hasShadow = true
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        ignoresMouseEvents = true

        let hostingView = NSHostingView(rootView: FloatingIslandView(appState: appState))
        contentView = hostingView

        positionAtTopCenter()

        cancellable = appState.$showIsland
            .receive(on: DispatchQueue.main)
            .sink { [weak self] show in
                if show {
                    self?.positionAtTopCenter()
                }
            }
    }

    private func positionAtTopCenter() {
        guard let screen = NSScreen.main else { return }
        let screenFrame = screen.visibleFrame
        let x = screenFrame.midX - frame.width / 2
        let y = screenFrame.maxY - 20
        setFrameOrigin(NSPoint(x: x, y: y))
    }
}
