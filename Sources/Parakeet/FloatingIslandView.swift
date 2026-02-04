import SwiftUI

struct WaveformView: View {
    @State private var animating = false

    private let barCount = 5
    private let barWidth: CGFloat = 3
    private let spacing: CGFloat = 2
    private let minHeight: CGFloat = 4
    private let maxHeight: CGFloat = 16

    var body: some View {
        HStack(spacing: spacing) {
            ForEach(0..<barCount, id: \.self) { index in
                RoundedRectangle(cornerRadius: barWidth / 2)
                    .fill(.primary)
                    .frame(width: barWidth, height: animating ? barHeight(for: index) : minHeight)
                    .animation(
                        .easeInOut(duration: 0.4)
                        .repeatForever(autoreverses: true)
                        .delay(Double(index) * 0.1),
                        value: animating
                    )
            }
        }
        .onAppear {
            animating = true
        }
    }

    private func barHeight(for index: Int) -> CGFloat {
        let heights: [CGFloat] = [10, 16, 12, 16, 10]
        return heights[index]
    }
}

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
                        WaveformView()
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
