import SwiftUI

struct SettingsGroup<Content: View>: View
{
    let title: String
    let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content)
    {
        self.title = title
        self.content = content()
    }

    var body: some View
    {
        VStack
        {
            Text(title)
                .font(.title2)
                .foregroundStyle(Color.headerLabel)
                .uuLeadingFullWidthStyle()
                .accessibilityAddTraits(.isHeader)

            VStack(spacing: AppStyling.stackSpacing)
            {
                content
                    .padding()
                    .background(Color.appBackground, in: RoundedRectangle(cornerRadius: 4))
            }
        }
        .applyCardStyle()
    }
}
