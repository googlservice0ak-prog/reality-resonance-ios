import Foundation
import Combine
import CoreMotion

@MainActor
final class MotionService: ObservableObject {
    static let shared = MotionService()

    @Published var acceleration: CMAcceleration = .init(x: 0, y: 0, z: 0)
    @Published var rotationRate: CMRotationRate = .init(x: 0, y: 0, z: 0)
    @Published var magneticField: CMMagneticField = .init(x: 0, y: 0, z: 0)
    @Published var attitude: CMAttitude?
    @Published var pressure: Double = 0
    @Published var relativeAltitude: Double = 0
    @Published var stability: Double = 0 // 0 = chaotic, 1 = still

    private let manager = CMMotionManager()
    private let altimeter = CMAltimeter()
    private let queue: OperationQueue = {
        let q = OperationQueue()
        q.qualityOfService = .userInitiated
        q.maxConcurrentOperationCount = 1
        return q
    }()

    private var recentAccelMag: [Double] = []
    private let stabilityWindow = 30 // ~0.5s at 60Hz

    init() {}

    func start() {
        let interval: TimeInterval = 1.0 / 60.0

        if manager.isDeviceMotionAvailable {
            manager.deviceMotionUpdateInterval = interval
            manager.startDeviceMotionUpdates(using: .xMagneticNorthZVertical, to: queue) { [weak self] motion, _ in
                guard let motion else { return }
                Task { @MainActor [weak self] in
                    self?.acceleration = motion.userAcceleration
                    self?.rotationRate = motion.rotationRate
                    self?.attitude = motion.attitude
                    self?.updateStability(from: motion.userAcceleration)
                }
            }
        }

        if manager.isMagnetometerAvailable {
            manager.magnetometerUpdateInterval = 1.0 / 30.0
            manager.startMagnetometerUpdates(to: queue) { [weak self] data, _ in
                guard let data else { return }
                Task { @MainActor [weak self] in
                    self?.magneticField = data.magneticField
                }
            }
        }

        if CMAltimeter.isRelativeAltitudeAvailable() {
            altimeter.startRelativeAltitudeUpdates(to: queue) { [weak self] data, _ in
                guard let data else { return }
                Task { @MainActor [weak self] in
                    self?.pressure = data.pressure.doubleValue * 10.0 // kPa
                    self?.relativeAltitude = data.relativeAltitude.doubleValue
                }
            }
        }
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
        manager.stopMagnetometerUpdates()
        altimeter.stopRelativeAltitudeUpdates()
    }

    private func updateStability(from accel: CMAcceleration) {
        let mag = sqrt(accel.x * accel.x + accel.y * accel.y + accel.z * accel.z)
        recentAccelMag.append(mag)
        if recentAccelMag.count > stabilityWindow {
            recentAccelMag.removeFirst(recentAccelMag.count - stabilityWindow)
        }
        let mean = recentAccelMag.reduce(0, +) / Double(recentAccelMag.count)
        let variance = recentAccelMag.reduce(0) { $0 + ($1 - mean) * ($1 - mean) } / Double(recentAccelMag.count)
        let std = sqrt(variance)
        // Smooth, asymptotic mapping: stable when std < 0.01 g
        let s = max(0, min(1, 1 - std * 30))
        self.stability = s
    }

    var magneticMagnitude: Double {
        sqrt(magneticField.x * magneticField.x + magneticField.y * magneticField.y + magneticField.z * magneticField.z)
    }
}
