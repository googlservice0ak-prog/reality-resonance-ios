import Foundation
import AVFoundation
import CoreMedia
import CoreVideo
import Combine
import QuartzCore

/// Photoplethysmography (PPG) via rear camera. The user covers the rear camera lens
/// with the pulp of a finger and turns the torch on; the analyzer averages the red
/// channel over each frame and looks for the heart-rate peak to estimate beats and HRV.
final class HRVAnalyzer: NSObject, ObservableObject {
    static let shared = HRVAnalyzer()

    @Published private(set) var isRunning: Bool = false
    @Published private(set) var instantaneousBPM: Double = 0
    @Published private(set) var rmssd: Double = 0 // ms — short-term HRV proxy
    @Published private(set) var coherenceScore: Double = 0 // 0-1
    @Published private(set) var signalStrength: Double = 0 // mean of red channel, 0-1

    private let session = AVCaptureSession()
    private let sessionQueue = DispatchQueue(label: "app.realityresonance.hrv.session")
    private let processingQueue = DispatchQueue(label: "app.realityresonance.hrv.processing")
    private let videoOutput = AVCaptureVideoDataOutput()

    // Sliding window of mean red intensity, sampled at ~30 Hz
    private var redValues: [Double] = []
    private var redTimestamps: [TimeInterval] = []
    private let windowSeconds: Double = 8

    // R-R interval history for HRV
    private var rrIntervalsMs: [Double] = []
    private var lastPeakTime: TimeInterval?

    private var configured = false

    func start() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            self.configureIfNeeded()
            if !self.session.isRunning {
                self.session.startRunning()
            }
            self.applyTorch(on: true)
            DispatchQueue.main.async {
                self.isRunning = true
                self.resetState()
            }
        }
    }

    func stop() {
        sessionQueue.async { [weak self] in
            guard let self else { return }
            self.applyTorch(on: false)
            if self.session.isRunning {
                self.session.stopRunning()
            }
            DispatchQueue.main.async {
                self.isRunning = false
                self.signalStrength = 0
            }
        }
    }

    private func configureIfNeeded() {
        guard !configured else { return }
        session.beginConfiguration()
        session.sessionPreset = .vga640x480
        if let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
           let input = try? AVCaptureDeviceInput(device: device),
           session.canAddInput(input) {
            session.addInput(input)
        }
        videoOutput.alwaysDiscardsLateVideoFrames = true
        videoOutput.videoSettings = [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA]
        videoOutput.setSampleBufferDelegate(self, queue: processingQueue)
        if session.canAddOutput(videoOutput) {
            session.addOutput(videoOutput)
        }
        session.commitConfiguration()
        configured = true
    }

    private func applyTorch(on: Bool) {
        guard let input = session.inputs.first as? AVCaptureDeviceInput else { return }
        let device = input.device
        guard device.hasTorch else { return }
        do {
            try device.lockForConfiguration()
            if on {
                try? device.setTorchModeOn(level: 0.6)
            } else {
                device.torchMode = .off
            }
            device.unlockForConfiguration()
        } catch {
            // ignore
        }
    }

    private func resetState() {
        redValues.removeAll()
        redTimestamps.removeAll()
        rrIntervalsMs.removeAll()
        lastPeakTime = nil
        instantaneousBPM = 0
        rmssd = 0
        coherenceScore = 0
    }
}

extension HRVAnalyzer: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput,
                       didOutput sampleBuffer: CMSampleBuffer,
                       from connection: AVCaptureConnection) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        let timestamp = CACurrentMediaTime()
        let mean = averageRed(pixelBuffer: pixelBuffer)
        DispatchQueue.main.async { [weak self] in
            self?.process(meanRed: mean, at: timestamp)
        }
    }

    private func averageRed(pixelBuffer: CVPixelBuffer) -> Double {
        CVPixelBufferLockBaseAddress(pixelBuffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, .readOnly) }
        let width = CVPixelBufferGetWidth(pixelBuffer)
        let height = CVPixelBufferGetHeight(pixelBuffer)
        let bytesPerRow = CVPixelBufferGetBytesPerRow(pixelBuffer)
        guard let base = CVPixelBufferGetBaseAddress(pixelBuffer) else { return 0 }
        let buffer = base.assumingMemoryBound(to: UInt8.self)
        let xStart = width / 4
        let xEnd = (width * 3) / 4
        let yStart = height / 4
        let yEnd = (height * 3) / 4
        var sum: UInt64 = 0
        var count: UInt64 = 0
        for y in stride(from: yStart, to: yEnd, by: 4) {
            let row = buffer.advanced(by: y * bytesPerRow)
            for x in stride(from: xStart, to: xEnd, by: 4) {
                // BGRA layout: B,G,R,A → red is at +2
                let r = row[x * 4 + 2]
                sum &+= UInt64(r)
                count &+= 1
            }
        }
        guard count > 0 else { return 0 }
        return Double(sum) / Double(count) / 255.0
    }

    private func process(meanRed: Double, at timestamp: TimeInterval) {
        signalStrength = meanRed
        guard meanRed > 0.45 else { return }

        redValues.append(meanRed)
        redTimestamps.append(timestamp)

        while let first = redTimestamps.first, timestamp - first > windowSeconds {
            redValues.removeFirst()
            redTimestamps.removeFirst()
        }

        guard redValues.count > 60 else { return }

        let mean = redValues.reduce(0, +) / Double(redValues.count)
        let detrended = redValues.map { $0 - mean }

        if let lastPeakIndex = findRecentPeak(detrended: detrended) {
            let peakTime = redTimestamps[lastPeakIndex]
            if let lastPeakTime, peakTime > lastPeakTime + 0.35 {
                let rrMs = (peakTime - lastPeakTime) * 1000
                if rrMs > 300 && rrMs < 1800 {
                    appendRR(rrMs)
                    self.lastPeakTime = peakTime
                }
            } else if lastPeakTime == nil {
                self.lastPeakTime = peakTime
            }
        }
    }

    private func findRecentPeak(detrended: [Double]) -> Int? {
        guard detrended.count > 10 else { return nil }
        let std = stdev(detrended)
        let threshold = std * 0.8
        let n = detrended.count
        for i in stride(from: n - 3, through: max(2, n - 6), by: -1) {
            if detrended[i] > detrended[i - 1],
               detrended[i] > detrended[i - 2],
               detrended[i] > detrended[i + 1],
               detrended[i] > threshold {
                return i
            }
        }
        return nil
    }

    private func appendRR(_ rrMs: Double) {
        rrIntervalsMs.append(rrMs)
        if rrIntervalsMs.count > 30 { rrIntervalsMs.removeFirst() }
        let bpm = 60_000.0 / rrMs
        instantaneousBPM = bpm
        rmssd = computeRMSSD()
        coherenceScore = computeCoherence()
    }

    private func computeRMSSD() -> Double {
        guard rrIntervalsMs.count >= 2 else { return 0 }
        var sumSq: Double = 0
        for i in 1..<rrIntervalsMs.count {
            let d = rrIntervalsMs[i] - rrIntervalsMs[i - 1]
            sumSq += d * d
        }
        return sqrt(sumSq / Double(rrIntervalsMs.count - 1))
    }

    private func computeCoherence() -> Double {
        guard rmssd > 0 else { return 0 }
        let scaled = (rmssd - 20) / 80
        return max(0, min(1, scaled))
    }

    private func stdev(_ values: [Double]) -> Double {
        guard !values.isEmpty else { return 0 }
        let m = values.reduce(0, +) / Double(values.count)
        let v = values.reduce(0) { $0 + ($1 - m) * ($1 - m) } / Double(values.count)
        return sqrt(v)
    }
}
