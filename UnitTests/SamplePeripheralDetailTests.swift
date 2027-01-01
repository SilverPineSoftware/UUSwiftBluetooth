import XCTest
import Combine
import CoreBluetooth
@testable import UUSwiftBluetooth

@MainActor
final class SamplePeripheralDetailTests: XCTestCase
{
    func testDataFormatsRoundTripAndRejectMalformedHex() throws
    {
        let data = Data([0x00, 0xAB, 0xFF])
        XCTAssertEqual(CharacteristicDataFormat.hex.display(data), "00 AB FF")
        XCTAssertEqual(try CharacteristicDataFormat.hex.data(from: "00 ab\nFF"), data)
        XCTAssertEqual(try CharacteristicDataFormat.utf8.data(from: "Hello"), Data("Hello".utf8))
        XCTAssertEqual(CharacteristicDataFormat.utf8.display(Data("Hello".utf8)), "Hello")
        XCTAssertNil(CharacteristicDataFormat.utf8.display(Data([0xFF])))
        XCTAssertThrowsError(try CharacteristicDataFormat.hex.data(from: "ABC"))
        XCTAssertThrowsError(try CharacteristicDataFormat.hex.data(from: "GG"))
    }

    func testConnectDiscoversAllServicesAndCharacteristicsAndDisconnects() async throws
    {
        let fixture = makeFixture()
        let model = PeripheralDetailViewModel(peripheral: fixture, centralManager: fixture.mockCentral)
        let ready = expectation(description: "Services and characteristics ready")
        let subscription = model.$state.dropFirst().sink
        { state in
            if state == .connected
            {
                ready.fulfill()
            }
        }
        model.connectAndDiscover()
        model.connectAndDiscover()
        await fulfillment(of: [ready], timeout: 3)
        XCTAssertNil(model.errorMessage)
        XCTAssertTrue(model.hasDiscoveredServices)
        XCTAssertEqual(model.services.map(\.uuid), ["180F", "180A"])
        XCTAssertEqual(model.services[0].characteristics.map(\.uuid), ["2A19"])
        XCTAssertEqual(model.services[1].characteristics.map(\.uuid), ["2A29"])
        XCTAssertTrue(model.services[0].isPrimary)
        let characteristic = try XCTUnwrap(model.services.first?.characteristics.first)
        let ended = expectation(description: "Disconnected")
        let endSubscription = model.$state.dropFirst().sink
        { state in
            if state == .disconnected
            {
                ended.fulfill()
            }
        }
        model.disconnect()
        XCTAssertFalse(characteristic.isConnected)
        await fulfillment(of: [ended], timeout: 3)
        XCTAssertNil(model.errorMessage)
        withExtendedLifetime((subscription, endSubscription))
        {
        }
    }

    func testConnectionFailureIsVisible() async
    {
        let fixture = makeFixture()
        fixture.mockCallbackError = NSError(domain: "SampleTests", code: 1, userInfo: [NSLocalizedDescriptionKey: "Connection test failure"])
        let model = PeripheralDetailViewModel(peripheral: fixture, centralManager: fixture.mockCentral)
        let failed = expectation(description: "Connection failed")
        let subscription = model.$state.dropFirst().sink
        { state in
            if state == .disconnected
            {
                failed.fulfill()
            }
        }
        model.connectAndDiscover()
        await fulfillment(of: [failed], timeout: 3)
        XCTAssertNotNil(model.errorMessage)
        XCTAssertTrue(model.services.isEmpty)
        withExtendedLifetime(subscription)
        {
        }
    }

    func testCharacteristicPropertiesValidationAndReadError() async
    {
        let fixture = makeFixture()
        let characteristic = CBMutableCharacteristic(type: CBUUID(string: "2A19"), properties: [.read, .write, .notify], value: nil, permissions: [.readable, .writeable])
        let service = CBMutableService(type: CBUUID(string: "180F"), primary: true)
        characteristic.setValue(service, forKey: "service")
        let model = CharacteristicViewModel(peripheral: fixture, characteristic: characteristic)
        XCTAssertTrue(model.canRead)
        XCTAssertTrue(model.canWrite)
        XCTAssertTrue(model.canNotify)
        XCTAssertFalse(model.canWriteWithoutResponse)
        model.editText = "invalid hex"
        model.write(withResponse: true)
        XCTAssertNotNil(model.errorMessage)
        XCTAssertFalse(model.isBusy)

        let failed = expectation(description: "Read error surfaced")
        let subscription = model.$errorMessage.compactMap
        {
            $0
        }
        .dropFirst()
        .sink
        { _ in
            failed.fulfill()
        }
        // The fixture is disconnected, so the wrapper rejects the read without hardware.
        model.read()
        await fulfillment(of: [failed], timeout: 3)
        XCTAssertFalse(model.isBusy)
        model.invalidate()
        XCTAssertFalse(model.isConnected)
        model.read()
        XCTAssertFalse(model.isBusy)
        withExtendedLifetime(subscription)
        {
        }
    }

    func testCharacteristicReadWriteAndNotificationUpdates() async throws
    {
        let fixture = makeFixture()
        let detail = PeripheralDetailViewModel(peripheral: fixture, centralManager: fixture.mockCentral)
        let ready = expectation(description: "Characteristic discovered before operations")
        let readySubscription = detail.$state.dropFirst().sink
        { state in
            if state == .connected
            {
                ready.fulfill()
            }
        }
        detail.connectAndDiscover()
        await fulfillment(of: [ready], timeout: 3)
        let model = try XCTUnwrap(detail.services.first?.characteristics.first)
        fixture.mockCentral.dispatchQueue.sync
        {
            let characteristic = fixture.services?.first?.characteristics?.first as? CBMutableCharacteristic
            characteristic?.value = Data([0x01])
        }

        await performOperation(model)
        {
            model.read()
        }
        XCTAssertNil(model.errorMessage)
        XCTAssertEqual(model.editText, "01")
        model.editText = "02 AB"
        await performOperation(model)
        {
            model.write(withResponse: true)
        }
        XCTAssertNil(model.errorMessage)
        XCTAssertEqual(model.statusMessage, "Write acknowledged")
        await performOperation(model)
        {
            model.write(withResponse: false)
        }
        XCTAssertNil(model.errorMessage)
        XCTAssertEqual(model.statusMessage, "Write sent without response; delivery is not confirmed")

        await performOperation(model)
        {
            model.toggleNotifications()
        }
        XCTAssertNil(model.errorMessage)
        XCTAssertTrue(model.isNotifying)
        let received = expectation(description: "Notification value displayed")
        let subscription = model.$value.dropFirst().sink
        { value in
            if value == Data([0x03])
            {
                received.fulfill()
            }
        }
        fixture.mockCentral.dispatchQueue.sync
        {
            guard let characteristic = fixture.services?.first?.characteristics?.first as? CBMutableCharacteristic else
            {
                XCTFail("Discovered characteristic missing")
                return
            }
            characteristic.value = Data([0x03])
            fixture.mockPeripheral.delegate?.peripheral?(fixture.mockPeripheral.backingPeripheral, didUpdateValueFor: characteristic, error: nil)
        }
        await fulfillment(of: [received], timeout: 3)
        XCTAssertEqual(model.editText, "03")
        await performOperation(model)
        {
            model.toggleNotifications()
        }
        XCTAssertFalse(model.isNotifying)
        XCTAssertNil(model.errorMessage)
        let ended = expectation(description: "Test connection cleaned up")
        let endSubscription = detail.$state.dropFirst().sink
        { state in
            if state == .disconnected
            {
                ended.fulfill()
            }
        }
        detail.disconnect()
        await fulfillment(of: [ended], timeout: 3)
        withExtendedLifetime((subscription, readySubscription, endSubscription))
        {
        }
    }

    func testReleasingDetailFlowDisconnectsItsPeripheral() async
    {
        let peripheralBackend = TestPeripheral()
        var backend: DetailRecordingCentral!
        let central = UUCentralManager(options: UUCentralManagerOptions(), injection:
        { queue, options in
            let delegate = UUCentralManagerDelegate()
            let injected = DetailRecordingCentral(delegate: delegate, queue: queue, options: options.coreBluetoothOptions)
            injected.mockPeripherals = [peripheralBackend.backingPeripheral]
            peripheralBackend.mockDispatchQueue = queue
            backend = injected
            return (delegate, injected)
        })
        let peripheral = UUPeripheral(dispatchQueue: central.dispatchQueue, centralState: .poweredOn, peripheral: peripheralBackend, advertisement: UUAdvertisement())
        var model: PeripheralDetailViewModel? = PeripheralDetailViewModel(peripheral: peripheral, centralManager: central)
        let ready = expectation(description: "Detail connection ready")
        let subscription = model!.$state.dropFirst().sink
        { state in
            if state == .connected
            {
                ready.fulfill()
            }
        }
        model?.connectAndDiscover()
        await fulfillment(of: [ready], timeout: 3)
        subscription.cancel()
        let cancelled = expectation(description: "Leaving detail flow cancels connection")
        backend.cancelled =
        {
            cancelled.fulfill()
        }
        model = nil
        await fulfillment(of: [cancelled], timeout: 3)
    }

    private func performOperation(_ model: CharacteristicViewModel, action: () -> Void) async
    {
        let completed = expectation(description: "Characteristic operation completed")
        let subscription = model.$isBusy.dropFirst().sink
        { busy in
            if !busy
            {
                completed.fulfill()
            }
        }
        action()
        await fulfillment(of: [completed], timeout: 3)
        withExtendedLifetime(subscription)
        {
        }
    }

    private func makeFixture() -> TestPeripheralFixture
    {
        let battery = CBMutableService(type: CBUUID(string: "180F"), primary: true)
        battery.characteristics = [CBMutableCharacteristic(type: CBUUID(string: "2A19"), properties: [.read, .write, .writeWithoutResponse, .notify], value: nil, permissions: [.readable, .writeable])]
        let device = CBMutableService(type: CBUUID(string: "180A"), primary: true)
        device.characteristics = [CBMutableCharacteristic(type: CBUUID(string: "2A29"), properties: [.read], value: nil, permissions: [.readable])]
        let fixture = TestPeripheralFixture()
        fixture.mockPeripheral.mockServices = [battery, device]
        return fixture
    }
}


private final class DetailRecordingCentral: TestCentralManager
{
    var cancelled: (() -> Void)?

    override func cancelPeripheralConnection(_ peripheral: CBPeripheral)
    {
        super.cancelPeripheralConnection(peripheral)
        cancelled?()
    }
}
