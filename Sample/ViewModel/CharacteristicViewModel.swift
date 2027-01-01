import Foundation
import Combine
import CoreBluetooth
import UUSwiftBluetooth

@MainActor
final class CharacteristicViewModel: ObservableObject, Identifiable
{
    let id = UUID()
    let uuid: String
    let name: String
    let properties: CBCharacteristicProperties
    @Published var editText = ""
    @Published var format: CharacteristicDataFormat = .hex
    {
        didSet
        {
            updateText()
        }
    }
    @Published private(set) var isNotifying: Bool
    @Published private(set) var isBusy = false
    @Published private(set) var isConnected = true
    @Published private(set) var errorMessage: String?
    @Published private(set) var statusMessage: String?
    @Published private(set) var value: Data?

    private let peripheral: UUPeripheral
    private let characteristic: any UUCBCharacteristic
    private var operationID: UUID?
    private var notificationID: UUID?

    init(peripheral: UUPeripheral, characteristic: any UUCBCharacteristic)
    {
        self.peripheral = peripheral
        self.characteristic = characteristic
        uuid = characteristic.uuid.uuidString
        name = characteristic.uuid.uuCommonName
        properties = characteristic.properties
        isNotifying = characteristic.isNotifying
        value = characteristic.value
        updateText()
    }

    var canRead: Bool
    {
        properties.contains(.read)
    }

    var canWrite: Bool
    {
        properties.contains(.write)
    }

    var canWriteWithoutResponse: Bool
    {
        properties.contains(.writeWithoutResponse)
    }

    var canNotify: Bool
    {
        !properties.intersection([.notify, .indicate, .notifyEncryptionRequired, .indicateEncryptionRequired]).isEmpty
    }

    func invalidate()
    {
        isConnected = false
        isBusy = false
        isNotifying = false
        operationID = nil
        notificationID = nil
    }

    func read()
    {
        guard canRead, let token = beginOperation() else
        {
            return
        }
        peripheral.readValue(for: characteristic, timeout: 20)
        { [weak self] data, error in
            Task
            { @MainActor [weak self] in
                guard let self, self.operationID == token else
                {
                    return
                }
                if error == nil
                {
                    self.value = data
                    self.updateText()
                }
                self.finish(token, error: error, success: "Value read")
            }
        }
    }

    func write(withResponse: Bool)
    {
        guard withResponse ? canWrite : canWriteWithoutResponse else
        {
            return
        }
        guard isConnected, !isBusy else
        {
            return
        }
        let data: Data
        do
        {
            data = try format.data(from: editText)
        }
        catch
        {
            errorMessage = error.localizedDescription
            statusMessage = nil
            return
        }
        guard let token = beginOperation() else
        {
            return
        }
        let completion: (Error?) -> Void =
        { [weak self] error in
            Task
            { @MainActor [weak self] in
                self?.finish(token, error: error, success: withResponse ? "Write acknowledged" : "Write sent without response; delivery is not confirmed")
            }
        }
        if withResponse
        {
            peripheral.writeValue(data: data, for: characteristic, timeout: 20, completion: completion)
        }
        else
        {
            peripheral.writeValueWithoutResponse(data: data, for: characteristic, completion: completion)
        }
    }

    func toggleNotifications()
    {
        guard canNotify, let token = beginOperation() else
        {
            return
        }
        let enabled = !isNotifying
        let listener = UUID()
        notificationID = enabled ? listener : nil
        peripheral.setNotifyValue(enabled: enabled, for: characteristic, timeout: 20, notifyHandler:
        { [weak self] data, error in
            Task
            { @MainActor [weak self] in
                guard let self, self.isConnected, self.notificationID == listener else
                {
                    return
                }
                if let error
                {
                    self.errorMessage = error.localizedDescription
                    return
                }
                self.value = data
                self.updateText()
            }
        }, completion:
        { [weak self] error in
            Task
            { @MainActor [weak self] in
                guard let self, self.operationID == token else
                {
                    return
                }
                if error == nil
                {
                    self.isNotifying = enabled
                }
                else
                {
                    self.notificationID = nil
                }
                self.finish(token, error: error, success: enabled ? "Notifications enabled" : "Notifications disabled")
            }
        })
    }

    private func beginOperation() -> UUID?
    {
        guard isConnected, !isBusy else
        {
            return nil
        }
        let token = UUID()
        operationID = token
        isBusy = true
        errorMessage = nil
        statusMessage = nil
        return token
    }

    private func finish(_ token: UUID, error: Error?, success: String)
    {
        guard operationID == token else
        {
            return
        }
        operationID = nil
        isBusy = false
        if let error
        {
            errorMessage = error.localizedDescription
        }
        else
        {
            statusMessage = success
        }
    }

    private func updateText()
    {
        guard let value else
        {
            editText = ""
            return
        }
        if let text = format.display(value)
        {
            editText = text
        }
        else
        {
            editText = ""
            errorMessage = "The value is not valid UTF-8. Select HEX to inspect its bytes."
        }
    }
}
