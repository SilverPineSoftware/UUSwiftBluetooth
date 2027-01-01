import SwiftUI
import UIKit

struct ScannerView: View
{
    @ObservedObject var viewModel: ScannerViewModel
    @AppStorage("scanningAllowDuplicates") private var allowDuplicates = false
    @AppStorage("sortOrder") private var sortOrder: SortOrder = .signalStrength
    @AppStorage("peripheralGrouping") private var grouping: PeripheralGrouping = .none
    @State private var selectedPeripheral: PeripheralSnapshot?

    private var displaySortOrder: SortOrder
    {
        viewModel.peripherals.isEmpty ? sortOrder : viewModel.sortOrder
    }

    var body: some View
    {
        VStack(spacing: 0)
        {
            MenuHeaderView(title: AppScreen.scanner.description)
            {
                ImageButton(
                    systemImage: viewModel.isScanning ? "pause.fill" : "play.fill",
                    width: 24,
                    height: 24)
                {
                    if viewModel.isScanning
                    {
                        viewModel.stop()
                    }
                    else
                    {
                        viewModel.start(allowDuplicates: allowDuplicates, sortOrder: sortOrder)
                    }
                }
                .accessibilityLabel(viewModel.isScanning ? "Pause scanning" : "Start scanning")
                .disabled(viewModel.isStopping)
                .opacity(viewModel.isStopping ? 0.5 : 1)
                .padding(EdgeInsets(top: 4, leading: 0, bottom: 4, trailing: 15))
            }

            Text("\(viewModel.peripherals.count) nearby peripherals · \(displaySortOrder.friendlyName)")
                .font(.uuBody)
                .foregroundStyle(Color.textLabel)
                .uuLeadingFullWidthStyle()
                .padding(EdgeInsets(top: 4, leading: AppStyling.horizontalPadding, bottom: 10, trailing: AppStyling.horizontalPadding))

            Divider()

            List
            {
                if let message = viewModel.errorMessage
                {
                    Text(message)
                        .foregroundStyle(.red)
                        .font(.callout)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                }
                if viewModel.peripherals.isEmpty
                {
                    ListSection(viewModel.isScanning ? "Looking for devices…" : "No peripherals yet")
                    {
                        Text("Use the play button above to scan for nearby Bluetooth devices. Devices appear here as they are discovered.")
                            .uuBodyStyle()
                    }
                }
                if grouping == .none
                {
                    peripheralRows(viewModel.peripherals)
                }
                else
                {
                    ForEach(grouping.groups(viewModel.peripherals))
                    { group in
                        Section
                        {
                            peripheralRows(group.peripherals)
                        }
                        header:
                        {
                            CopyableGroupHeader(title: group.title)
                        }
                    }
                }
            }
            .applyListStyle()
        }
        .onDisappear(perform: viewModel.stop)
        .navigationDestination(item: $selectedPeripheral)
        { snapshot in
            if let peripheral = viewModel.peripheral(identifier: snapshot.id)
            {
                PeripheralDetailView(snapshot: snapshot, peripheral: peripheral, centralManager: viewModel.centralManager)
            }
            else
            {
                ContentUnavailableView("Peripheral unavailable", systemImage: "exclamationmark.triangle", description: Text("Go back and scan again to rediscover this device."))
                    .toolbar(.visible, for: .navigationBar)
            }
        }
    }

    private func peripheralRows(_ peripherals: [PeripheralSnapshot]) -> some View
    {
        ForEach(peripherals)
        { peripheral in
            Button
            {
                viewModel.stop()
                selectedPeripheral = peripheral
            }
            label:
            {
                PeripheralRowView(peripheral: peripheral)
            }
            .buttonStyle(.plain)
            .applyCardStyle()
        }
    }

}

private struct PeripheralRowView: View
{
    let peripheral: PeripheralSnapshot

    var body: some View
    {
        HStack(alignment: .center)
        {
            VStack(alignment: .leading, spacing: 8)
            {
                Text(peripheral.name)
                    .font(.title2)
                Text(peripheral.id.uuidString)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
                Text("\(peripheral.rssi) dBm")
                    .font(.body.monospaced())
                Text(peripheral.isConnectable ? "Connectable" : "Not connectable")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Image(systemName: "chevron.right")
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
        }
    }
}


private struct CopyableGroupHeader: View
{
    let title: String
    @State private var copyID: UUID?

    var body: some View
    {
        Button
        {
            UIPasteboard.general.string = title
            copyID = UUID()
        }
        label:
        {
            HStack
            {
                Text(title)
                    .font(.headline.monospaced())
                    .foregroundStyle(Color.textLabel)
                Spacer()
                if copyID != nil
                {
                    Text("Copied")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .textCase(nil)
        .accessibilityLabel(title)
        .accessibilityHint("Copies the group header to the clipboard")
        .accessibilityValue(copyID == nil ? "" : "Copied")
        .task(id: copyID)
        {
            guard copyID != nil else
            {
                return
            }
            do
            {
                try await Task.sleep(for: .seconds(1.5))
            }
            catch
            {
                return
            }
            copyID = nil
        }
    }
}
