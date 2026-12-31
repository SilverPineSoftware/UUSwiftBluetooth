import SwiftUI

struct ActionButton: View
{
    let title: String
    let action: () -> Void

    init(_ title: String, action: @escaping () -> Void)
    {
        self.title = title
        self.action = action
    }

    var body: some View
    {
        Button(action: action)
        {
            Text(title)
                .font(.uuBody)
                .foregroundStyle(Color.textBody)
                .padding()
        }
        .buttonStyle(.plain)
        .background
        {
            Capsule()
                .fill(Color.cardBackground)
        }
        .listRowSeparator(.hidden)
        .listRowBackground(Color.clear)
        .frame(maxWidth: .infinity, alignment: .center)
    }
}
