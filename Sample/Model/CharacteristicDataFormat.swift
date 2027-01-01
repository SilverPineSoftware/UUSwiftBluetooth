import Foundation

enum CharacteristicDataFormat: String, CaseIterable
{
    case hex = "HEX"
    case utf8 = "UTF-8"

    func display(_ data: Data) -> String?
    {
        switch self
        {
            case .hex:
                return data.map
                {
                    String(format: "%02X", $0)
                }
                .joined(separator: " ")
            case .utf8:
                return String(data: data, encoding: .utf8)
        }
    }

    func data(from text: String) throws -> Data
    {
        if self == .utf8
        {
            return Data(text.utf8)
        }
        let compact = text.filter
        {
            !$0.isWhitespace
        }
        guard compact.count.isMultiple(of: 2), compact.allSatisfy(\.isHexDigit) else
        {
            throw ValueError.invalidHex
        }
        var data = Data()
        var index = compact.startIndex
        while index < compact.endIndex
        {
            let next = compact.index(index, offsetBy: 2)
            guard let byte = UInt8(compact[index..<next], radix: 16) else
            {
                throw ValueError.invalidHex
            }
            data.append(byte)
            index = next
        }
        return data
    }

    enum ValueError: LocalizedError
    {
        case invalidHex

        var errorDescription: String?
        {
            "Enter complete hexadecimal byte pairs, separated by optional whitespace."
        }
    }
}
