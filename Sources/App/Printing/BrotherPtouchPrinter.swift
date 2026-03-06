import CoreBluetooth
import Foundation

final class BrotherPtouchPrinter: NSObject, LabelPrinter {
    let displayName = "Brother P-touch"

    private lazy var central = CBCentralManager(delegate: self, queue: .main)
    private var discoveredPeripheral: CBPeripheral?

    var isReady: Bool {
        central.state == .poweredOn && discoveredPeripheral != nil
    }

    override init() {
        super.init()
    }

    func startDiscovery() {
        guard central.state == .poweredOn else { return }
        central.scanForPeripherals(withServices: nil, options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
    }

    func stopDiscovery() {
        central.stopScan()
    }

    func print(_ composed: ComposedLabel) async throws {
        guard isReady else {
            throw AppError.printerNotReady
        }

        // Replace this with Brother iOS SDK print logic for your model.
        throw AppError.notImplemented("Brother SDK print pipeline is not wired yet. Add SDK calls in BrotherPtouchPrinter.print(_:).")
    }
}

extension BrotherPtouchPrinter: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        if central.state == .poweredOn {
            startDiscovery()
        } else {
            discoveredPeripheral = nil
        }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String : Any],
                        rssi RSSI: NSNumber) {
        let name = peripheral.name?.lowercased() ?? ""
        if name.contains("pt-") || name.contains("p-touch") || name.contains("brother") {
            discoveredPeripheral = peripheral
            central.stopScan()
        }
    }
}