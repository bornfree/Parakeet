import Cocoa

final class HotkeyManager: @unchecked Sendable {
    private var eventTap: CFMachPort?
    private let appState: AppState

    init(appState: AppState) {
        self.appState = appState
    }

    func start() {
        let mask: CGEventMask = (1 << CGEventType.flagsChanged.rawValue)

        let callback: CGEventTapCallBack = { _, _, event, refcon -> Unmanaged<CGEvent>? in
            guard let refcon else { return Unmanaged.passRetained(event) }
            let manager = Unmanaged<HotkeyManager>.fromOpaque(refcon).takeUnretainedValue()

            let keycode = event.getIntegerValueField(.keyboardEventKeycode)
            // Right Option key = keycode 61
            guard keycode == 61 else { return Unmanaged.passRetained(event) }

            let flags = event.flags
            let optionDown = flags.contains(.maskAlternate)

            DispatchQueue.main.async {
                if optionDown {
                    manager.appState.toggleRecording()
                }
            }

            return Unmanaged.passRetained(event)
        }

        eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .listenOnly,
            eventsOfInterest: mask,
            callback: callback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        )

        guard let eventTap else {
            print("Failed to create event tap. Check Accessibility permissions.")
            return
        }

        let runLoopSource = CFMachPortCreateRunLoopSource(nil, eventTap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: eventTap, enable: true)
    }

    func stop() {
        if let eventTap {
            CGEvent.tapEnable(tap: eventTap, enable: false)
        }
    }
}
