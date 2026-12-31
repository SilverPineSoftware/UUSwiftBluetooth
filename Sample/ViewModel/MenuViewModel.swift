import SwiftUI
import Combine

@MainActor
final class MenuViewModel: ObservableObject
{
    @Published private(set) var isMenuVisible = false
    @Published private(set) var currentScreen: AppScreen
    let screens: [AppScreen]

    init(screens: [AppScreen] = AppScreen.allCases, initialScreen: AppScreen = .home)
    {
        self.screens = screens
        currentScreen = initialScreen
    }

    func goto(_ screen: AppScreen)
    {
        currentScreen = screen
        hide()
    }

    func show()
    {
        withAnimation(.easeInOut(duration: 0.2))
        {
            isMenuVisible = true
        }
    }

    func hide()
    {
        withAnimation(.easeInOut(duration: 0.2))
        {
            isMenuVisible = false
        }
    }
}
