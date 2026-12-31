import SwiftUI

struct AppStyling
{
    static let horizontalPadding: CGFloat = 15
    static let stackSpacing: CGFloat = 4
}

extension Font
{
    static var uuHeading1: Font
    {
        .largeTitle.weight(.light)
    }

    static var uuBody: Font
    {
        .body.weight(.bold).monospaced()
    }
}

extension View
{
    func uuLeadingFullWidthStyle() -> some View
    {
        frame(maxWidth: .infinity, alignment: .leading)
            .multilineTextAlignment(.leading)
    }

    func uuBodyStyle() -> some View
    {
        font(.uuBody)
            .foregroundStyle(.secondary)
            .uuLeadingFullWidthStyle()
    }

    func applyCardStyle() -> some View
    {
        padding(EdgeInsets(top: 24, leading: 15, bottom: 24, trailing: 15))
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: 4))
            .overlay
            {
                RoundedRectangle(cornerRadius: 4)
                    .stroke(Color.cardBackgroundBorder, lineWidth: 1)
            }
            .listRowSeparator(.hidden)
            .listRowBackground(Color.clear)
    }

    func applyListStyle() -> some View
    {
        listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(Color.appBackground)
    }
}
