import SwiftUI

struct ListSection<Content: View>: View
{
    let title: String
    @ViewBuilder let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content)
    {
        self.title = title
        self.content = content()
    }

    var body: some View
    {
        VStack(alignment: .leading, spacing: AppStyling.stackSpacing)
        {
            Text(title)
                .font(.title2)
                .foregroundStyle(Color.headerLabel)
                .accessibilityAddTraits(.isHeader)
            content
        }
        .applyCardStyle()
    }
}
