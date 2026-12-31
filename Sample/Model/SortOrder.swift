import UUSwiftBluetooth

enum SortOrder: String, CaseIterable
{
    case signalStrength
    case localNameAZ
    case localNameZA
    case discoveryTimeFirstToLast
    case discoveryTimeLastToFirst

    var friendlyName: String
    {
        switch self
        {
            case .signalStrength: return "Signal Strength"
            case .localNameAZ: return "Local Name (A–Z)"
            case .localNameZA: return "Local Name (Z–A)"
            case .discoveryTimeFirstToLast: return "Oldest to Newest"
            case .discoveryTimeLastToFirst: return "Newest to Oldest"
        }
    }

    var sortComparator: any UUPeripheralComparator
    {
        switch self
        {
            case .signalStrength:
                return UUPeripheralRssiComparator(ascending: false)
            case .localNameAZ:
                return UUPeripheralFriendlyNameComparator(ascending: true)
            case .localNameZA:
                return UUPeripheralFriendlyNameComparator(ascending: false)
            case .discoveryTimeFirstToLast:
                return UUPeripheralFirstDiscoveryTimeComparator(ascending: true)
            case .discoveryTimeLastToFirst:
                return UUPeripheralFirstDiscoveryTimeComparator(ascending: false)
        }
    }
}
