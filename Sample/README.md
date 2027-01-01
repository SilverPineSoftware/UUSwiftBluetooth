# SwiftUI Bluetooth sample

Open `UUSwiftBluetooth.xcodeproj`, select **Sample**, and run on an iPhone or iPad. The sample target links and embeds the project's Bluetooth library. A physical Bluetooth Low Energy device is required for real scanning; Simulator can display the UI.

The app follows the UUSwiftNetworking sample's structure:

- `SampleApp.swift` owns view models with `@StateObject` and injects the menu through the environment.
- `Model/` holds screen definitions, strings, styling, and immutable advertisement snapshots.
- `View/RootView.swift` selects the current screen and presents the dimmer and sliding menu.
- `View/Widget/` holds `MenuHeaderView`, `ListSection`, `ActionButton`, and `TwoLineLabelRowView`.
- `ViewModel/MenuViewModel.swift` owns selection and menu visibility with a single animation state.
- `Services/AppServices.swift` constructs the Bluetooth dependency; `ScannerViewModel` accepts an injected `UUBluetoothStack`.

To reuse the UI foundation in another sample, copy the menu view/model, `AppScreen`, `AppStyling`, `AppStrings`, the widgets, and the named color assets. Replace the screen cases and RootView's screen switch. These components use SwiftUI and Foundation without Bluetooth dependencies. Keep feature services and view models in the new sample. The helpers remain app-local while their common API takes shape.

## Behavior

Bluetooth initialization and the system permission prompt happen only after **Play** in the scanner header. Each scan clears the previous results and uses the persisted sort order from Settings: signal strength (the default), local name A–Z/Z–A, or discovery time oldest/newest first. The scanner subtitle shows the order used for the displayed results; settings changes apply to the next scan. Duplicate advertisements are opt-in and persisted with `@AppStorage`. Scanning stops when opening the menu, selecting a peripheral, leaving the scanner, or making the scene inactive. Returning does not automatically restart scanning. Start is disabled while an asynchronous stop is finishing.

Peripheral details show an immutable advertisement snapshot, including identifier, RSSI, connectability, advertised services, manufacturer bytes, and the last advertisement timestamp. The sample does not connect to peripherals or perform GATT reads or writes.

Grouping is persisted separately and changes the displayed results immediately. **None** keeps a flat list. **Primary Service** groups by the first advertised service UUID, orders group headers by UUID, and places devices without advertised services last. A peripheral appears once, even if it advertises multiple services. The scanner's selected sorting is preserved within each group.

## Validation

Build the sample:

```sh
xcodebuild -project UUSwiftBluetooth.xcodeproj -scheme Sample -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

The existing UnitTests target compiles the sample's focused models directly. Its `SampleViewModelTests` use a fake scanner and monitor without creating a native Bluetooth manager:

```sh
xcodebuild -project UUSwiftBluetooth.xcodeproj -scheme Library -testPlan UnitTests -destination 'platform=iOS Simulator,name=iPhone 18 Pro' -only-testing:UnitTests/SampleViewModelTests CODE_SIGNING_ALLOWED=NO test
```

On a physical device, verify permission denial, Bluetooth off/on, start/stop/restart, duplicate updates, device details, menu navigation, and backgrounding. Those checks need real Bluetooth hardware.
