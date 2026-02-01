# Parakeet

A minimal macOS app for voice-to-text. Press the Right Option key to record, press again to transcribe and paste at your cursor.

Built with Swift and [NVIDIA's Parakeet TDT 0.6B v2](https://huggingface.co/nvidia/parakeet-tdt-0.6b-v2) model. ~390 lines of code total.

## How it works

1. Press **Right Option** to start recording
2. A floating indicator appears at the top of your screen
3. Press **Right Option** again to stop
4. Audio is transcribed locally and pasted at your cursor

No configuration needed. Models download automatically on first launch.

## Install

```bash
./install.sh
```

This builds a release binary and creates `/Applications/Parakeet.app`.

To start at login: System Settings → General → Login Items → add Parakeet.

## Build from source

```bash
swift build -c release
```

## Requirements

- macOS 14.0+
- Apple Silicon
- Microphone permission
- Accessibility permission (for global hotkey)

## Architecture

| File | Purpose |
|------|---------|
| `ParakeetApp.swift` | App entry point, menu bar setup |
| `AppState.swift` | Central state management |
| `HotkeyManager.swift` | Right Option key listener via CGEvent tap |
| `AudioRecorder.swift` | 16kHz mono audio capture |
| `TranscriptionEngine.swift` | Parakeet model loading and inference |
| `FloatingIslandWindow.swift` | Floating status window |
| `FloatingIslandView.swift` | Recording/transcribing UI |
| `PasteService.swift` | Clipboard management and Cmd+V simulation |
| `Permissions.swift` | Permission requests |

## Dependencies

- [FluidAudioSwift](https://github.com/fluidpay/FluidAudioSwift) - Audio framework with Parakeet ASR support
- [swift-transformers](https://github.com/huggingface/swift-transformers) - ML model execution

## License

MIT
