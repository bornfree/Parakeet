import SwiftUI

struct FloatingIslandView: View {
    @ObservedObject var appState: AppState

    var body: some View {
        Group {
            if appState.showIsland {
                HStack(spacing: 8) {
                    if appState.isRecording {
                        Circle()
                            .fill(.red)
                            .frame(width: 8, height: 8)
                        Text("Recording...")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.primary)
                    } else if appState.isTranscribing {
                        ProgressView()
                            .controlSize(.small)
                        Text("Transcribing...")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(.primary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(.ultraThinMaterial, in: Capsule())
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .animation(.easeInOut(duration: 0.2), value: appState.showIsland)
        .animation(.easeInOut(duration: 0.15), value: appState.isRecording)
    }
}
