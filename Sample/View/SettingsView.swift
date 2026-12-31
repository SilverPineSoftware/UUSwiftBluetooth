import SwiftUI

struct SettingsView: View
{
    @AppStorage("scanningAllowDuplicates") private var allowDuplicates = false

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
                    Text("Receive repeated advertisements to refresh signal strength. Changes apply to the next scan. Each new scan starts a fresh discovery list, sorted by strongest signal.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                }
            }
            .applyListStyle()
        }
    }
}
