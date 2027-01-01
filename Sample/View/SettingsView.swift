import SwiftUI

struct SettingsView: View
{
    @AppStorage("scanningAllowDuplicates") private var allowDuplicates = false

    @AppStorage("sortOrder") private var sortOrder: SortOrder = .signalStrength

    @AppStorage("peripheralGrouping") private var grouping: PeripheralGrouping = .none

    var body: some View
    {
        VStack(spacing: 0)
        {
            MenuHeaderView(.settings)
            List
            {
                ListSection("Scanning")
                {
                    Toggle("Allow duplicate advertisements", isOn: $allowDuplicates)
                    Text("Receive repeated advertisements to refresh signal strength. Changes apply to the next scan. Each new scan starts a fresh discovery list.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                }
                ListSection("Sorting")
                {
                    ForEach(SortOrder.allCases, id: \.self)
                    { order in
                        Button
                        {
                            sortOrder = order
                        }
                        label:
                        {
                            HStack
                            {
                                Text(order.friendlyName)
                                    .font(.uuBody)
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Color.accentColor)
                                    .opacity(sortOrder == order ? 1 : 0)
                                    .accessibilityHidden(true)
                            }
                            .padding(.vertical, 8)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(sortOrder == order ? .isSelected : [])
                    }
                    Text("The selected sort order applies to the next scan.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                }
                ListSection("Grouping")
                {
                    ForEach(PeripheralGrouping.allCases, id: \.self)
                    { option in
                        Button
                        {
                            grouping = option
                        }
                        label:
                        {
                            HStack
                            {
                                Text(option.friendlyName)
                                    .font(.uuBody)
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "checkmark")
                                    .foregroundStyle(Color.accentColor)
                                    .opacity(grouping == option ? 1 : 0)
                                    .accessibilityHidden(true)
                            }
                            .padding(.vertical, 8)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(grouping == option ? .isSelected : [])
                    }
                    Text("Primary Service uses the first advertised service UUID. Devices without an advertised service appear in a separate group. The selected sort order is preserved within each group.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                }
            }
            .applyListStyle()
        }
    }
}
