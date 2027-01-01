import SwiftUI
import UUSwiftBluetooth

struct CharacteristicRowView: View
{
    @ObservedObject var viewModel: CharacteristicViewModel
    let isReady: Bool

    var body: some View
    {
        VStack(alignment: .leading, spacing: 12)
        {
            TwoLineLabelRowView(label: "Characteristic UUID", value: viewModel.uuid)
            TwoLineLabelRowView(label: "Name", value: viewModel.name)
            TwoLineLabelRowView(label: "Properties", value: viewModel.properties.uuDescription())
            TwoLineLabelRowView(label: "Notifying", value: viewModel.isNotifying ? "Yes" : "No")

            Picker("Value format", selection: $viewModel.format)
            {
                ForEach(CharacteristicDataFormat.allCases, id: \.self)
                { format in
                    Text(format.rawValue).tag(format)
                }
            }
            .pickerStyle(.segmented)

            if viewModel.canWrite || viewModel.canWriteWithoutResponse
            {
                TextField("Value to write", text: $viewModel.editText, axis: .vertical)
                    .font(.body.monospaced())
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .accessibilityLabel("Characteristic value")
            }
            else
            {
                TwoLineLabelRowView(label: "Value", value: viewModel.value == nil ? "No value read" : viewModel.editText)
            }

            ViewThatFits(in: .horizontal)
            {
                HStack
                {
                    controls
                }
                VStack(alignment: .leading)
                {
                    controls
                }
            }
            .buttonStyle(.bordered)
            .disabled(!isReady || !viewModel.isConnected || viewModel.isBusy)

            if viewModel.isBusy
            {
                ProgressView("Working…")
            }
            if let error = viewModel.errorMessage
            {
                Text(error)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
            if let status = viewModel.statusMessage
            {
                Text(status)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var controls: some View
    {
        if viewModel.canNotify
        {
            Button(viewModel.isNotifying ? "Stop notifications" : "Notify", action: viewModel.toggleNotifications)
        }
        if viewModel.canRead
        {
            Button("Read", action: viewModel.read)
        }
        if viewModel.canWrite
        {
            Button("Write")
            {
                viewModel.write(withResponse: true)
            }
        }
        if viewModel.canWriteWithoutResponse
        {
            Button("Write without response")
            {
                viewModel.write(withResponse: false)
            }
        }
    }
}
