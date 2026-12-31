import SwiftUI

struct MenuHeaderView<RightView: View>: View
{
    let title: String
    let rightView: RightView
    @EnvironmentObject private var menuViewModel: MenuViewModel

    init(title: String, @ViewBuilder rightView: () -> RightView)
    {
        self.title = title
        self.rightView = rightView()
    }

    var body: some View
    {
        VStack
        {
            HStack
            {
                ImageButton(systemImage: "line.3.horizontal", width: 24, height: 24, action: menuViewModel.show)
                    .accessibilityLabel("Open menu")
                    .padding(EdgeInsets(top: 4, leading: 15, bottom: 4, trailing: 0))
                Spacer()
                rightView
            }
            .padding(EdgeInsets(top: 0, leading: 15, bottom: 8, trailing: 15))

            Text(title.uppercased())
                .font(.uuHeading1)
                .foregroundStyle(Color.textLabel)
                .padding(.horizontal, AppStyling.horizontalPadding)
                .uuLeadingFullWidthStyle()
                .accessibilityAddTraits(.isHeader)
        }
        .background(Color.appBackground)
    }
}

extension MenuHeaderView where RightView == EmptyView
{
    init(title: String)
    {
        self.init(title: title)
        {
            EmptyView()
        }
    }

    init(_ screen: AppScreen)
    {
        self.init(title: screen.description)
    }
}
