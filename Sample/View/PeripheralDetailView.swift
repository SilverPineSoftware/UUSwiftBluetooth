import SwiftUI

struct PeripheralDetailView: View
{
    let peripheral: PeripheralSnapshot
    @Environment(\.dismiss) private var dismiss

    var body: some View
    {
        NavigationStack
        {
            List
            {
                ListSection("Peripheral")
                {
                    TwoLineLabelRowView(label: "Name", value: peripheral.name)
                    TwoLineLabelRowView(label: "Identifier", value: peripheral.id.uuidString)
                    TwoLineLabelRowView(label: "RSSI", value: "\(peripheral.rssi) dBm")
                    TwoLineLabelRowView(label: "Connectable", value: peripheral.isConnectable ? "Yes" : "No")
                }
                ListSection("Advertisement")
                {
                    TwoLineLabelRowView(label: "Advertised services", value: peripheral.services.isEmpty ? "None advertised" : peripheral.services.joined(separator: "\n"))
                    TwoLineLabelRowView(label: "Manufacturer data", value: peripheral.manufacturerData ?? "Not advertised")
                    TwoLineLabelRowView(label: "Last seen", value: peripheral.timestamp.formatted(date: .abbreviated, time: .standard))
                    Text("Advertisement snapshot captured when scanning stopped. Advertised services may be a subset of the device’s services.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .applyListStyle()
            .navigationTitle("Peripheral details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar
            {
                ToolbarItem(placement: .confirmationAction)
                {
                    Button("Done", action: dismiss.callAsFunction)
                }
            }
        }
    }
}
