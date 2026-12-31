import XCTest
import Combine
import CoreBluetooth
import UUSwiftBluetooth

@MainActor
final class SampleViewModelTests: XCTestCase
{
    func testCreatingScannerDoesNotAccessBluetooth()
    {
        let stack = SampleTestStack()
        let model = ScannerViewModel(stack: stack)
        model.stop()
        XCTAssertEqual(stack.scannerAccessCount, 0)
        XCTAssertFalse(model.isScanning)
        XCTAssertFalse(model.isStopping)
    }

    func testStartPassesSettingsAndIgnoresRepeatedStart()
    {
        let stack = SampleTestStack()
        let model = ScannerViewModel(stack: stack)
        model.start(allowDuplicates: true, sortOrder: .localNameZA)
        model.start(allowDuplicates: false, sortOrder: .signalStrength)
        XCTAssertTrue(model.isScanning)
        XCTAssertEqual(stack.testScanner.startCount, 1)
        XCTAssertTrue(stack.testScanner.config.allowDuplicates)
        XCTAssertEqual(model.sortOrder, .localNameZA)
        XCTAssertTrue(stack.testScanner.config.peripheralSorting is UUPeripheralFriendlyNameComparator)
        XCTAssertEqual(stack.testScanner.config.peripheralSorting?.ascending, false)
    }

    func testSelectedSortOrderConfiguresScanner()
    {
        for order in SortOrder.allCases
        {
            let stack = SampleTestStack()
            let model = ScannerViewModel(stack: stack)
            model.start(allowDuplicates: false, sortOrder: order)
            XCTAssertEqual(model.sortOrder, order)
            let comparator = stack.testScanner.config.peripheralSorting
            switch order
            {
                case .signalStrength:
                    XCTAssertTrue(comparator is UUPeripheralRssiComparator)
                    XCTAssertEqual(comparator?.ascending, false)
                case .localNameAZ, .localNameZA:
                    XCTAssertTrue(comparator is UUPeripheralFriendlyNameComparator)
                    XCTAssertEqual(comparator?.ascending, order == .localNameAZ)
                case .discoveryTimeFirstToLast, .discoveryTimeLastToFirst:
                    XCTAssertTrue(comparator is UUPeripheralFirstDiscoveryTimeComparator)
                    XCTAssertEqual(comparator?.ascending, order == .discoveryTimeFirstToLast)
            }
        }
    }

    func testStopPreventsRestartUntilScannerFinishes() async
    {
        let stack = SampleTestStack()
        let model = ScannerViewModel(stack: stack)
        model.start(allowDuplicates: false)
        model.stop()
        model.start(allowDuplicates: true)
        XCTAssertFalse(model.isScanning)
        XCTAssertTrue(model.isStopping)
        XCTAssertEqual(stack.testScanner.stopCount, 1)
        XCTAssertEqual(stack.testScanner.startCount, 1)

        let finished = expectation(description: "Scanner finished stopping")
        let subscription = model.$isStopping.dropFirst().sink
        { stopping in
            if !stopping
            {
                finished.fulfill()
            }
        }
        stack.testScanner.ended(stack.testScanner, nil)
        await fulfillment(of: [finished], timeout: 2)
        model.start(allowDuplicates: true)
        XCTAssertEqual(stack.testScanner.startCount, 2)
        XCTAssertTrue(stack.testScanner.config.allowDuplicates)
        withExtendedLifetime(subscription)
        {
        }
    }

    func testScannerFailureIsShownAndAllowsRetry() async
    {
        let stack = SampleTestStack()
        let model = ScannerViewModel(stack: stack)
        model.start(allowDuplicates: false)
        let failed = expectation(description: "Error published")
        let subscription = model.$errorMessage.compactMap
        {
            $0
        }
        .sink
        { message in
            XCTAssertEqual(message, "Bluetooth test failure")
            failed.fulfill()
        }
        let error = NSError(domain: "SampleTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "Bluetooth test failure"])
        stack.testScanner.ended(stack.testScanner, error)
        await fulfillment(of: [failed], timeout: 2)
        XCTAssertFalse(model.isScanning)
        model.start(allowDuplicates: false)
        XCTAssertNil(model.errorMessage)
        XCTAssertEqual(stack.testScanner.startCount, 2)
        withExtendedLifetime(subscription)
        {
        }
    }

    func testMenuSelectionClosesMenu()
    {
        let menu = MenuViewModel()
        menu.show()
        XCTAssertTrue(menu.isMenuVisible)
        menu.goto(.scanner)
        XCTAssertEqual(menu.currentScreen, .scanner)
        XCTAssertFalse(menu.isMenuVisible)
    }
}

private final class SampleTestScanner: UUPeripheralScanner
{
    var isScanning = false
    var config = UUPeripheralScannerConfig()
    var peripherals: [UUPeripheral] = []
    var started: UUPeripheralScannerStartedCallback =
    { _ in
    }
    var ended: UUPeripheralScannerStoppedCallback =
    { _, _ in
    }
    var listChanged: UUPeripheralListChangedCallback =
    { _, _ in
    }
    var startCount = 0
    var stopCount = 0

    func start()
    {
        startCount += 1
        isScanning = true
    }

    func stop()
    {
        stopCount += 1
        isScanning = false
    }

    func getPeripheral(identifier: UUID) -> UUPeripheral?
    {
        nil
    }
}

private final class SampleTestMonitor: UUManagerStateMonitor
{
    var managerState: CBManagerState = .poweredOn

    func registerForStateChanges(identifier: String, handler: @escaping UUCBManagerStateBlock)
    {
    }
}

private final class SampleTestStack: UUBluetoothStack
{
    let configuration: UUBluetoothConfiguration
    let testScanner = SampleTestScanner()
    let managerStateMonitor: any UUManagerStateMonitor = SampleTestMonitor()
    let authorizationStatus: CBManagerAuthorization = .allowedAlways
    var scannerAccessCount = 0

    var centralManager: UUCentralManager
    {
        fatalError("These sample tests must never create a native Bluetooth manager.")
    }

    var scanner: any UUPeripheralScanner
    {
        scannerAccessCount += 1
        return testScanner
    }

    required init(configuration: UUBluetoothConfiguration = UUBluetoothConfiguration())
    {
        self.configuration = configuration
    }

    func initialize()
    {
    }
}
