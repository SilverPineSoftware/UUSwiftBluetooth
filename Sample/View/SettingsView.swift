import SwiftUI

struct SettingsView: View
{
    @AppStorage("scanningAllowDuplicates") private var allowDuplicates = false

    @AppStorage("sortOrder") private var sortOrder: SortOrder = .signalStrength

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
            }
            .applyListStyle()
        }
    }
}
