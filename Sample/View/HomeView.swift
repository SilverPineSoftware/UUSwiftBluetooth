import SwiftUI

struct HomeView: View
{
    var body: some View
    {
        VStack(spacing: 0)
        {
            MenuHeaderView(title: AppStrings.appName)

            ScrollView
            {
                Text(AppStrings.welcome)
                    .uuBodyStyle()
                    .padding(AppStyling.horizontalPadding)
                Spacer()
            }
        }
        .background(Color.appBackground)
    }
}

#Preview
{
    HomeView()
        .environmentObject(MenuViewModel())
}
