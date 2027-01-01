import SwiftUI
import UUSwiftBluetooth

struct PeripheralDetailView: View
{
    let snapshot: PeripheralSnapshot
    @StateObject private var viewModel: PeripheralDetailViewModel
    @State private var isViewingServices = false

    init(snapshot: PeripheralSnapshot, peripheral: UUPeripheral, centralManager: UUCentralManager)
    {
        self.snapshot = snapshot
        _viewModel = StateObject(wrappedValue: PeripheralDetailViewModel(peripheral: peripheral, centralManager: centralManager))
    }

    private var peripheralLabel: String
    {
        let name = snapshot.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? snapshot.id.uuidString : name
    }

    var body: some View
    {
        List
        {
            ListSection("Peripheral")
            {
                TwoLineLabelRowView(label: "Name", value: snapshot.name)
                TwoLineLabelRowView(label: "Identifier", value: snapshot.id.uuidString)
                TwoLineLabelRowView(label: "RSSI at discovery", value: "\(snapshot.rssi) dBm")
                TwoLineLabelRowView(label: "Connectable advertisement", value: snapshot.isConnectable ? "Yes" : "No")
            }
            ListSection("Advertisement")
            {
                TwoLineLabelRowView(label: "Advertised services", value: snapshot.services.isEmpty ? "None advertised" : snapshot.services.joined(separator: "\n"))
                TwoLineLabelRowView(label: "Manufacturer data", value: snapshot.manufacturerData ?? "Not advertised")
                TwoLineLabelRowView(label: "Last seen", value: snapshot.timestamp.formatted(date: .abbreviated, time: .standard))
            }
            ActionButton("View Services")
            {
                isViewingServices = true
            }
        }
        .applyListStyle()
        .navigationTitle(snapshot.name.isEmpty ? "Peripheral details" : snapshot.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .navigationDestination(isPresented: $isViewingServices)
        {
            PeripheralServicesView(viewModel: viewModel, peripheralLabel: peripheralLabel)
        }
        .onChange(of: isViewingServices)
        { _, isPresented in
            if !isPresented
            {
                viewModel.disconnect()
            }
        }
        .onAppear
        {
            if !isViewingServices
            {
                viewModel.disconnect()
            }
        }
    }
}
