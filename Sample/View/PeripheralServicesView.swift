import SwiftUI

struct PeripheralServicesView: View
{
    @ObservedObject var viewModel: PeripheralDetailViewModel
    let peripheralLabel: String

    var body: some View
    {
        List
        {
            ListSection("Connection")
            {
                Text(viewModel.state.rawValue)
                    .uuBodyStyle()
                if viewModel.state == .disconnected
                {
                    ActionButton("Connect & Discover", action: viewModel.connectAndDiscover)
                }
                else
                {
                    if viewModel.state == .connecting || viewModel.state == .discovering
                    {
                        ProgressView()
                    }
                    ActionButton("Disconnect", action: viewModel.disconnect)
                        .disabled(viewModel.state == .disconnecting)
                    if viewModel.state == .connected
                    {
                        ActionButton("Discover Services", action: viewModel.discoverServices)
                    }
                }
                if let error = viewModel.errorMessage
                {
                    Text(error)
                        .font(.callout)
                        .foregroundStyle(.red)
                }
            }
            Section("Services · \(viewModel.services.count)")
            {
                ForEach(viewModel.services)
                { service in
                    NavigationLink
                    {
                        ServiceDetailView(viewModel: viewModel, peripheralLabel: peripheralLabel, serviceID: service.id)
                    }
                    label:
                    {
                        ServiceRowView(service: service)
                    }
                    .applyCardStyle()
                }
                if viewModel.hasDiscoveredServices && viewModel.services.isEmpty
                {
                    Text("No services discovered.")
                        .foregroundStyle(.secondary)
                }
            }
        }
        .applyListStyle()
        .navigationTitle("Services")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar
        {
            ToolbarItem(placement: .principal)
            {
                NavigationTitleView(title: "Services", subtitle: peripheralLabel)
            }
        }
    }
}
