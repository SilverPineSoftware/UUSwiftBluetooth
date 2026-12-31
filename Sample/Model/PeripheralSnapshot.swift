import Foundation
import CoreBluetooth
import UUSwiftBluetooth

/// Immutable advertisement values keep UI rendering independent of the scanner's mutable peripherals.
struct PeripheralSnapshot: Identifiable, Hashable, Sendable
{
    let id: UUID
    let name: String
    let rssi: Int
    let isConnectable: Bool
    let services: [String]
    let manufacturerData: String?
    let timestamp: Date

    init(_ peripheral: UUPeripheral)
    {
        id = peripheral.identifier
        name = peripheral.friendlyName
        rssi = peripheral.rssi
        isConnectable = peripheral.advertisement.isConnectable
        services = peripheral.advertisement.services?.map(\.uuidString) ?? []
        manufacturerData = peripheral.advertisement.manufacturingData?.map
        {
            String(format: "%02X", $0)
        }
        .joined(separator: " ")
        timestamp = peripheral.advertisement.timestamp
    }

    init(id: UUID, name: String, rssi: Int, isConnectable: Bool, services: [String], manufacturerData: String?, timestamp: Date)
    {
        self.id = id
        self.name = name
        self.rssi = rssi
        self.isConnectable = isConnectable
        self.services = services
        self.manufacturerData = manufacturerData
        self.timestamp = timestamp
    }
}
