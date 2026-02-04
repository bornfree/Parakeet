import SwiftUI
import AVFoundation

@MainActor
final class AppState: ObservableObject {
    @Published var isRecording = false
    @Published var isTranscribing = false
    @Published var showIsland = false
    @Published var modelsReady = false

    let audioRecorder = AudioRecorder()
    let transcriptionEngine = TranscriptionEngine()

    func toggleRecording() {
        if isRecording {
            stopRecordingAndTranscribe()
        } else {
            startRecording()
        }
    }

    func startRecording() {
        guard modelsReady else { return }
        isRecording = true
        showIsland = true
        audioRecorder.startRecording()
    }

    func cancelRecording() {
        _ = audioRecorder.stopRecording()
        isRecording = false
        showIsland = false
    }

    func stopRecordingAndTranscribe() {
        let samples = audioRecorder.stopRecording()
        isRecording = false
        isTranscribing = true

        Task {
            defer {
                isTranscribing = false
                showIsland = false
            }
            do {
                let text = try await transcriptionEngine.transcribe(samples: samples)
                if !text.isEmpty {
                    PasteService.paste(text)
                }
            } catch {
                print("Transcription failed: \(error)")
            }
        }
    }
}
