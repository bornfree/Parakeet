import AVFoundation

final class AudioRecorder: @unchecked Sendable {
    private let engine = AVAudioEngine()
    private var buffer = [Float]()
    private let bufferLock = NSLock()

    func startRecording() {
        bufferLock.lock()
        buffer.removeAll()
        bufferLock.unlock()

        let inputNode = engine.inputNode
        let hwFormat = inputNode.inputFormat(forBus: 0)

        guard let desiredFormat = AVAudioFormat(
            commonFormat: .pcmFormatFloat32,
            sampleRate: 16000,
            channels: 1,
            interleaved: false
        ) else { return }

        guard let converter = AVAudioConverter(from: hwFormat, to: desiredFormat) else {
            print("Failed to create audio converter")
            return
        }

        inputNode.installTap(onBus: 0, bufferSize: 4096, format: hwFormat) { [weak self] pcmBuffer, _ in
            guard let self else { return }
            let ratio = 16000.0 / hwFormat.sampleRate
            let frameCapacity = AVAudioFrameCount(Double(pcmBuffer.frameLength) * ratio)
            guard frameCapacity > 0,
                  let convertedBuffer = AVAudioPCMBuffer(
                      pcmFormat: desiredFormat,
                      frameCapacity: frameCapacity
                  ) else { return }

            var error: NSError?
            converter.convert(to: convertedBuffer, error: &error) { _, outStatus in
                outStatus.pointee = .haveData
                return pcmBuffer
            }

            if let channelData = convertedBuffer.floatChannelData?[0] {
                let samples = Array(UnsafeBufferPointer(
                    start: channelData,
                    count: Int(convertedBuffer.frameLength)
                ))
                self.bufferLock.lock()
                self.buffer.append(contentsOf: samples)
                self.bufferLock.unlock()
            }
        }

        do {
            try engine.start()
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }

    func stopRecording() -> [Float] {
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        bufferLock.lock()
        let samples = buffer
        buffer.removeAll()
        bufferLock.unlock()
        return samples
    }
}
