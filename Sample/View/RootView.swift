import SwiftUI

struct RootView: View
{
    @EnvironmentObject private var menuViewModel: MenuViewModel
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject var scannerViewModel: ScannerViewModel

    var body: some View
    {
        NavigationStack
        {
            ZStack(alignment: .leading)
            {
                screen
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .accessibilityHidden(menuViewModel.isMenuVisible)

                if menuViewModel.isMenuVisible
                {
                    Color.fullScreenDim.opacity(0.5)
                        .ignoresSafeArea()
                        .onTapGesture(perform: menuViewModel.hide)
                        .accessibilityLabel("Close menu")
                        .accessibilityAddTraits(.isButton)
                        .zIndex(1)
                    MenuView(menuViewModel: menuViewModel)
                        .transition(.move(edge: .leading))
                        .zIndex(2)
                }
            }
            .background(Color.appBackground)
            .toolbar(.hidden, for: .navigationBar)
        }
        .onChange(of: scenePhase)
        { _, phase in
            if phase != .active
            {
                scannerViewModel.stop()
            }
        }
        .onChange(of: menuViewModel.isMenuVisible)
        { _, isVisible in
            if isVisible && scannerViewModel.isScanning
            {
                scannerViewModel.stop()
            }
        }
    }

    @ViewBuilder
    private var screen: some View
    {
        switch menuViewModel.currentScreen
        {
            case .home: HomeView()
            case .scanner: ScannerView(viewModel: scannerViewModel)
            case .settings: SettingsView()
            case .about: AboutView()
        }
    }
}

#Preview
{
    RootView(scannerViewModel: ScannerViewModel(stack: AppServices.makeBluetoothStack()))
        .environmentObject(MenuViewModel())
}
