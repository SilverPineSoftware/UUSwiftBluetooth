import Combine
import CoreBluetooth
import UUSwiftBluetooth

@MainActor
final class ScannerViewModel: ObservableObject
{
    @Published private(set) var peripherals: [PeripheralSnapshot] = []
    @Published private(set) var sortOrder: SortOrder = .signalStrength
    @Published private(set) var isScanning = false
    @Published private(set) var isStopping = false
    @Published private(set) var status = "Ready to scan"
    @Published var errorMessage: String?

    private let stack: any UUBluetoothStack
    private var scanner: (any UUPeripheralScanner)?
    private var wantsScanning = false
    private let monitorIdentifier = UUID().uuidString

    init(stack: any UUBluetoothStack)
    {
        self.stack = stack
    }

    var centralManager: UUCentralManager
    {
        stack.centralManager
    }

    func peripheral(identifier: UUID) -> UUPeripheral?
    {
        scanner?.getPeripheral(identifier: identifier)
    }

    func start(allowDuplicates: Bool, sortOrder: SortOrder = .signalStrength)
    {
        guard !wantsScanning, !isStopping else
        {
            return
        }

        self.sortOrder = sortOrder
        errorMessage = nil
        wantsScanning = true
        status = "Starting Bluetooth…"
        configureIfNeeded()
        scanner?.config = UUPeripheralScannerConfig(
            allowDuplicates: allowDuplicates,
            peripheralSorting: sortOrder.sortComparator)
        peripherals = []
        isScanning = true
        scanner?.start()
    }

    func stop()
    {
        guard wantsScanning else
        {
            return
        }
        wantsScanning = false
        isScanning = false
        isStopping = true
        scanner?.stop()
        status = "Scan paused"
    }

    private func configureIfNeeded()
    {
        guard scanner == nil else
        {
            return
        }

        // First access intentionally happens after the user chooses Start scanning.
        var scanner = stack.scanner
        scanner.started =
        { [weak self] _ in
            Task
            { @MainActor [weak self] in
                guard let self, self.wantsScanning else
                {
                    return
                }
                self.isScanning = true
                self.status = "Scanning for nearby peripherals"
            }
        }
        scanner.listChanged =
        { [weak self] _, peripherals in
            let snapshots = peripherals.map(PeripheralSnapshot.init)
            Task
            { @MainActor [weak self] in
                guard let self, self.wantsScanning else
                {
                    return
                }
                self.peripherals = snapshots
            }
        }
        scanner.ended =
        { [weak self] _, error in
            let message = error?.localizedDescription
            Task
            { @MainActor [weak self] in
                guard let self else
                {
                    return
                }
                self.isScanning = false
                self.isStopping = false
                self.wantsScanning = false
                if let message
                {
                    self.errorMessage = message
                }
                self.updateStatus(self.stack.managerStateMonitor.managerState)
            }
        }
        self.scanner = scanner
        stack.managerStateMonitor.registerForStateChanges(identifier: monitorIdentifier)
        { [weak self] state in
            Task
            { @MainActor [weak self] in
                self?.updateStatus(state)
            }
        }
    }

    private func updateStatus(_ state: CBManagerState)
    {
        switch state
        {
            case .poweredOn:
                status = isScanning ? "Scanning for nearby peripherals" : "Ready to scan"
            case .poweredOff:
                status = "Turn on Bluetooth in Settings to scan."
            case .unauthorized:
                status = "Allow Bluetooth access in Settings to scan."
            case .unsupported:
                status = "Bluetooth Low Energy is unavailable on this device."
            case .resetting:
                status = "Bluetooth is restarting. Try scanning again shortly."
            case .unknown:
                status = "Waiting for Bluetooth…"
            @unknown default:
                status = "Bluetooth is unavailable."
        }
    }
}
