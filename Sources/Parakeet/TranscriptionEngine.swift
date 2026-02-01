import FluidAudio

final class TranscriptionEngine: @unchecked Sendable {
    private var asrManager: AsrManager?
    private var models: AsrModels?

    func preloadModels() async {
        do {
            print("Downloading/loading Parakeet TDT 0.6B v2 models...")
            models = try await AsrModels.downloadAndLoad(version: .v2)
            let manager = AsrManager()
            try await manager.initialize(models: models!)
            asrManager = manager
            print("Models loaded and ready.")
        } catch {
            print("Failed to load models: \(error)")
        }
    }

    var isReady: Bool {
        asrManager != nil && models != nil
    }

    func transcribe(samples: [Float]) async throws -> String {
        guard let asrManager else {
            throw TranscriptionError.modelsNotLoaded
        }
        let result = try await asrManager.transcribe(samples)
        return result.text
    }
}

enum TranscriptionError: Error, CustomStringConvertible {
    case modelsNotLoaded

    var description: String {
        switch self {
        case .modelsNotLoaded:
            return "Models are not loaded yet. Please wait for initial setup to complete."
        }
    }
}
