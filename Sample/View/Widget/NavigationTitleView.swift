import SwiftUI

struct NavigationTitleView: View
{
    let title: String
    let subtitle: String

    var body: some View
    {
        VStack(spacing: 2)
        {
            Text(title)
                .font(.headline)
            Text(subtitle)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .truncationMode(.middle)
        }
        .accessibilityElement(children: .combine)
    }
}
