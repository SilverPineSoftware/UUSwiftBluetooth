import UUSwiftBluetooth

/// Compose app dependencies here; the shared views have no Bluetooth dependency.
struct AppServices
{
    static func makeBluetoothStack() -> any UUBluetoothStack
    {
        UUCoreBluetoothStack(configuration: UUBluetoothConfiguration(
            centralOptions: UUCentralManagerOptions(showPowerAlert: false)))
    }
}
