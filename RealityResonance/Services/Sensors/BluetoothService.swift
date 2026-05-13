import Foundation
import CoreBluetooth
import Combine

@MainActor
final class BluetoothService: NSObject, ObservableObject {
    static let shared = BluetoothService()

    @Published var nearbyDeviceCount: Int = 0
    @Published var ambientSignalStrengthDb: Double = -100
    @Published var isScanning: Bool = false
    @Published var isBroadcasting: Bool = false

    private var central: CBCentralManager?
    private var peripheral: CBPeripheralManager?
    private var devices: [UUID: Int] = [:] // peripheralID -> last RSSI

    override init() {
        super.init()
    }

    func startScanning() {
        if central == nil {
            central = CBCentralManager(delegate: self, queue: nil)
        } else {
            tryStartScanning()
        }
    }

    func stopScanning() {
        central?.stopScan()
        isScanning = false
    }

    func startBroadcast(intentionUUID: UUID) {
        if peripheral == nil {
            peripheral = CBPeripheralManager(delegate: self, queue: nil)
        }
        pendingIntentionUUID = intentionUUID
        tryStartBroadcast()
    }

    func stopBroadcast() {
        peripheral?.stopAdvertising()
        isBroadcasting = false
    }

    private var pendingIntentionUUID: UUID?

    private func tryStartScanning() {
        guard let central, central.state == .poweredOn else { return }
        central.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
        isScanning = true
    }

    private func tryStartBroadcast() {
        guard let peripheral, peripheral.state == .poweredOn,
              let uuid = pendingIntentionUUID else { return }
        let service = CBUUID(nsuuid: uuid)
        let advertisement: [String: Any] = [
            CBAdvertisementDataLocalNameKey: "RealityResonance",
            CBAdvertisementDataServiceUUIDsKey: [service]
        ]
        peripheral.startAdvertising(advertisement)
        isBroadcasting = true
    }
}

extension BluetoothService: CBCentralManagerDelegate {
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        Task { @MainActor in self.tryStartScanning() }
    }

    nonisolated func centralManager(_ central: CBCentralManager,
                                    didDiscover peripheral: CBPeripheral,
                                    advertisementData: [String : Any],
                                    rssi RSSI: NSNumber) {
        let id = peripheral.identifier
        let rssi = RSSI.intValue
        Task { @MainActor in
            self.devices[id] = rssi
            self.nearbyDeviceCount = self.devices.count
            if !self.devices.isEmpty {
                let avg = Double(self.devices.values.reduce(0, +)) / Double(self.devices.count)
                self.ambientSignalStrengthDb = avg
            }
        }
    }
}

extension BluetoothService: CBPeripheralManagerDelegate {
    nonisolated func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        Task { @MainActor in self.tryStartBroadcast() }
    }
}
