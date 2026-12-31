import SwiftUI

@main
struct SampleApp: App
{
    @StateObject private var menuViewModel = MenuViewModel()
    @StateObject private var scannerViewModel = ScannerViewModel(stack: AppServices.makeBluetoothStack())

    var body: some Scene
    {
        WindowGroup
        {
            RootView(scannerViewModel: scannerViewModel)
                .environmentObject(menuViewModel)
        }
    }
}
