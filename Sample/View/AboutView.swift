import SwiftUI

struct AboutView: View
{
    var body: some View
    {
        VStack(spacing: 0)
        {
            MenuHeaderView(.about)

            List
            {
                SettingsGroup(AppStrings.noteFromTheDevsSectionTitle)
                {
                    Text(AppStrings.noteFromTheDevs)
                        .uuBodyStyle()
                }
            }
            .applyListStyle()
        }
        .background(Color.appBackground)
    }
}

#Preview
{
    AboutView()
        .environmentObject(MenuViewModel())
}
