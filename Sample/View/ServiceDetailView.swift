import SwiftUI

struct ServiceDetailView: View
{
    @ObservedObject var viewModel: PeripheralDetailViewModel
    let peripheralLabel: String
    let serviceID: UUID

    private var service: ServiceDetails?
    {
        viewModel.services.first
        {
            $0.id == serviceID
        }
    }

    var body: some View
    {
        List
        {
            if let service
            {
                ListSection("Service")
                {
                    TwoLineLabelRowView(label: "UUID", value: service.uuid)
                    TwoLineLabelRowView(label: "Name", value: service.name)
                    TwoLineLabelRowView(label: "Primary service", value: service.isPrimary ? "Yes" : "No")
                }
                if viewModel.state != .connected
                {
                    Text(viewModel.state.rawValue)
                        .font(.callout)
                        .foregroundStyle(.secondary)
                    if let error = viewModel.errorMessage
                    {
                        Text(error)
                            .font(.callout)
                            .foregroundStyle(.red)
                    }
                }
                Section("Characteristics · \(service.characteristics.count)")
                {
                    ForEach(service.characteristics)
                    { characteristic in
                        CharacteristicRowView(viewModel: characteristic, isReady: viewModel.state == .connected)
                            .applyCardStyle()
                    }
                    if viewModel.state == .connected && service.characteristics.isEmpty
                    {
                        Text("No characteristics discovered for this service.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            else
            {
                Text("This service is no longer available. Go back to Services and discover again.")
                    .foregroundStyle(.secondary)
            }
        }
        .applyListStyle()
        .navigationTitle("Service details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar
        {
            ToolbarItem(placement: .principal)
            {
                NavigationTitleView(title: "Service details", subtitle: peripheralLabel)
            }
        }
    }
}
