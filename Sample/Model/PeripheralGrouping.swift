import Foundation

enum PeripheralGrouping: String, CaseIterable
{
    case none
    case primaryService

    var friendlyName: String
    {
        switch self
        {
            case .none: return "None"
            case .primaryService: return "Primary Service"
        }
    }

    /// Advertisements have no designated primary service; use the first advertised UUID.
    /// Keep the scanner's sort order within each group, with unadvertised services last.
    func groups(_ peripherals: [PeripheralSnapshot]) -> [PeripheralGroup]
    {
        guard !peripherals.isEmpty else
        {
            return []
        }
        guard self == .primaryService else
        {
            return [PeripheralGroup(serviceUUID: nil, peripherals: peripherals)]
        }

        let grouped = Dictionary(grouping: peripherals)
        { peripheral in
            peripheral.services.first?.uppercased() ?? ""
        }
        let keys = grouped.keys.sorted
        { lhs, rhs in
            if lhs.isEmpty
            {
                return false
            }
            if rhs.isEmpty
            {
                return true
            }
            return lhs < rhs
        }
        return keys.map
        { key in
            PeripheralGroup(serviceUUID: key.isEmpty ? nil : key, peripherals: grouped[key] ?? [])
        }
    }
}

struct PeripheralGroup: Identifiable
{
    let serviceUUID: String?
    let peripherals: [PeripheralSnapshot]

    var id: String
    {
        serviceUUID ?? "no-advertised-service"
    }

    var title: String
    {
        serviceUUID ?? "No Advertised Service"
    }
}
