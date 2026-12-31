import SwiftUI

private func MenuButton(_ title: String, action: @escaping () -> Void) -> some View
{
    Button(action: action)
    {
        Text(title)
            .font(.uuHeading1)
            .foregroundColor(.primary)
            .padding(.vertical, 4)
    }
}

struct MenuView: View
{
    @ObservedObject var menuViewModel: MenuViewModel

    var body: some View
    {
        HStack
        {
            VStack(alignment: .leading)
            {
                Spacer()
                ForEach(menuViewModel.screens)
                { screen in
                    MenuButton(screen.description)
                    {
                        menuViewModel.goto(screen)
                    }
                    .padding(.leading, 20)
                    .accessibilityAddTraits(menuViewModel.currentScreen == screen ? .isSelected : [])
                }
                Spacer()
                Text(AppStrings.version)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                Text(AppStrings.copyright)
                    .font(.subheadline)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
            }
            .frame(maxHeight: .infinity)
            .containerRelativeFrame(.horizontal)
            { width, _ in
                width * 0.7
            }
            .background(Color.cardBackground)
            .accessibilityAddTraits(.isModal)
            .accessibilityAction(.escape, menuViewModel.hide)
            Spacer()
        }
    }
}
