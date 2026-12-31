import Foundation

struct AppStrings
{
    static let appName = "Bluetooth Sample"
    static let welcome =
    """
    Welcome to the UUSwiftBluetooth sample application!

    Use the menu option in the upper left to explore the different samples.

    We hope you enjoy it!
    """
    static let noteFromTheDevsSectionTitle = "A note from the devs"
    static let noteFromTheDevs =
    """
    UUSwiftBluetooth is a thin, lightweight wrapper around Apple’s CoreBluetooth framework.

    We built it to make delegate-driven Bluetooth operations easier to use through completion blocks, while keeping CoreBluetooth’s concepts and behavior familiar.

    Our goal is to provide a small, readable layer for scanning, connecting, and working with Bluetooth Low Energy peripherals.

    This sample app demonstrates discovering nearby peripherals and inspecting their advertisements.

    Whether you use the library or borrow ideas for your own app, we hope it saves you time and helps you build something solid.

    Thank you for using UUSwiftBluetooth!
    """

    static let copyright = "© Silverpine Software, LLC"

    static var version: String
    {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleShortVersionString"] as? String ?? "1.0"
        let build = info?["CFBundleVersion"] as? String ?? "1"
        return "Version \(version) (\(build))"
    }
}
