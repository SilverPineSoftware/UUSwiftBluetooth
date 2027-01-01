import SwiftUI

struct ServiceRowView: View
{
    let service: ServiceDetails

    var body: some View
    {
        VStack(alignment: .leading, spacing: 8)
        {
            Text(service.name)
                .font(.title3)
                .foregroundColor(.primary)
            Text(service.uuid)
                .font(.body.monospaced())
                .foregroundStyle(.secondary)
            Text(service.isPrimary ? "Primary service" : "Secondary service")
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}
