import SwiftUI

@main
struct ParakeetApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        Settings { EmptyView() }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private let appState = AppState()
    private var hotkeyManager: HotkeyManager!
    private var floatingWindow: FloatingIslandWindow!

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Menu bar icon
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        if let button = statusItem.button {
            button.image = NSImage(systemSymbolName: "waveform", accessibilityDescription: "Parakeet")
        }

        let menu = NSMenu()
        menu.addItem(NSMenuItem(title: "Quit Parakeet", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        statusItem.menu = menu

        // Floating island
        floatingWindow = FloatingIslandWindow(appState: appState)
        floatingWindow.orderFront(nil)

        // Request permissions
        Permissions.requestMicrophoneAccess()
        Permissions.checkAccessibility()

        // Preload models
        Task {
            await appState.transcriptionEngine.preloadModels()
            await MainActor.run {
                appState.modelsReady = true
            }
        }

        // Start hotkey listener
        hotkeyManager = HotkeyManager(appState: appState)
        hotkeyManager.start()
    }
}
