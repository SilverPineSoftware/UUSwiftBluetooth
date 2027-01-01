import Foundation
import Combine
import CoreBluetooth
import UUSwiftBluetooth

struct ServiceDetails: Identifiable
{
    let id = UUID()
    let uuid: String
    let name: String
    let isPrimary: Bool
    var characteristics: [CharacteristicViewModel] = []
}

@MainActor
final class PeripheralDetailViewModel: ObservableObject
{
    enum ConnectionState: String
    {
        case disconnected = "Disconnected"
        case connecting = "Connecting…"
        case discovering = "Discovering services and characteristics…"
        case connected = "Connected"
        case disconnecting = "Disconnecting…"
    }

    @Published private(set) var state: ConnectionState = .disconnected
    @Published private(set) var services: [ServiceDetails] = []
    @Published private(set) var errorMessage: String?
    @Published private(set) var hasDiscoveredServices = false
    private let peripheral: UUPeripheral
    private let centralManager: UUCentralManager
    private var connectionID: UUID?
    private var discoveryID: UUID?

    init(peripheral: UUPeripheral, centralManager: UUCentralManager)
    {
        self.peripheral = peripheral
        self.centralManager = centralManager
    }

    isolated deinit
    {
        // Also clean up if navigation skips directly out of the entire detail flow.
        if connectionID != nil, state != .disconnecting
        {
            centralManager.disconnect(peripheral, timeout: 20)
        }
    }

    func connectAndDiscover()
    {
        guard state == .disconnected else
        {
            return
        }
        let token = UUID()
        connectionID = token
        errorMessage = nil
        hasDiscoveredServices = false
        services = []
        state = .connecting
        centralManager.connect(peripheral, timeout: 20, connected:
        { [weak self] in
            Task
            { @MainActor [weak self] in
                guard let self, self.connectionID == token, self.state == .connecting else
                {
                    return
                }
                self.beginDiscovery()
            }
        }, disconnected:
        { [weak self] error in
            Task
            { @MainActor [weak self] in
                guard let self, self.connectionID == token else
                {
                    return
                }
                self.invalidateCharacteristics()
                self.state = .disconnected
                self.connectionID = nil
                self.discoveryID = nil
                if let error
                {
                    self.errorMessage = error.localizedDescription
                }
            }
        })
    }

    func disconnect()
    {
        guard connectionID != nil, state != .disconnecting else
        {
            return
        }
        discoveryID = nil
        invalidateCharacteristics()
        state = .disconnecting
        centralManager.disconnect(peripheral, timeout: 20)
    }

    func discoverServices()
    {
        guard state == .connected else
        {
            return
        }
        guard !services.flatMap(\.characteristics).contains(where:
        {
            $0.isBusy || $0.isNotifying
        }) else
        {
            errorMessage = "Stop notifications and wait for pending operations before rediscovering services."
            return
        }
        beginDiscovery()
    }

    private func beginDiscovery()
    {
        invalidateCharacteristics()
        services = []
        hasDiscoveredServices = false
        errorMessage = nil
        state = .discovering
        let token = UUID()
        discoveryID = token
        peripheral.discoverServices(serviceUUIDs: nil, timeout: 20)
        { [weak self] discovered, error in
            Task
            { @MainActor [weak self] in
                guard let self, self.discoveryID == token else
                {
                    return
                }
                if let error
                {
                    self.finishDiscovery(error)
                    return
                }
                let discovered = discovered ?? []
                self.services = discovered.map
                {
                    ServiceDetails(uuid: $0.uuid.uuidString, name: $0.uuid.uuCommonName, isPrimary: $0.isPrimary)
                }
                self.hasDiscoveredServices = true
                self.discoverCharacteristics(discovered, index: 0, token: token)
            }
        }
    }

    private func discoverCharacteristics(_ discovered: [any UUCBService], index: Int, token: UUID)
    {
        guard discoveryID == token else
        {
            return
        }
        guard index < discovered.count else
        {
            finishDiscovery(nil)
            return
        }
        peripheral.discoverCharacteristics(characteristicUUIDs: nil, for: discovered[index], timeout: 20)
        { [weak self] characteristics, error in
            Task
            { @MainActor [weak self] in
                guard let self, self.discoveryID == token else
                {
                    return
                }
                if let error
                {
                    // Retain the other services and continue discovering the rest.
                    self.errorMessage = error.localizedDescription
                }
                else
                {
                    self.services[index].characteristics = (characteristics ?? []).map
                    {
                        CharacteristicViewModel(peripheral: self.peripheral, characteristic: $0)
                    }
                }
                self.discoverCharacteristics(discovered, index: index + 1, token: token)
            }
        }
    }

    private func finishDiscovery(_ error: Error?)
    {
        discoveryID = nil
        state = .connected
        if let error
        {
            errorMessage = error.localizedDescription
        }
    }

    private func invalidateCharacteristics()
    {
        for service in services
        {
            for characteristic in service.characteristics
            {
                characteristic.invalidate()
            }
        }
    }
}
