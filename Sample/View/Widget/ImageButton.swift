import SwiftUI

struct ImageButton: View
{
    let systemImage: String
    var width: CGFloat = 40
    var height: CGFloat = 40
    let action: () -> Void

    var body: some View
    {
        Button(action: action)
        {
            Image(systemName: systemImage)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: width, height: height)
                .foregroundStyle(Color.textBody)
        }
        .buttonStyle(.plain)
    }
}
