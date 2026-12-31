import Foundation

enum AppScreen: String, CaseIterable, CustomStringConvertible, Identifiable
{
    case home
    case scanner
    case settings
    case about

    var id: Self
    {
        self
    }

    var description: String
    {
        switch self
        {
            case .home: return "Home"
            case .scanner: return "Scanner"
            case .settings: return "Settings"
            case .about: return "About"
        }
    }
}
