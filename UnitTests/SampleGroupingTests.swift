import XCTest

final class SampleGroupingTests: XCTestCase
{
    func testNonePreservesFlatOrder()
    {
        let peripherals = [peripheral(["180F"]), peripheral(["180D"]), peripheral([])]
        let groups = PeripheralGrouping.none.groups(peripherals)
        XCTAssertEqual(groups.count, 1)
        XCTAssertEqual(groups.first?.peripherals, peripherals)
    }

    func testPrimaryServiceUsesFirstUUIDAndPreservesOrderWithinGroups()
    {
        let first = peripheral(["180F", "180D"])
        let second = peripheral(["180D", "180F"])
        let third = peripheral(["180F"])
        let groups = PeripheralGrouping.primaryService.groups([first, second, third])
        XCTAssertEqual(groups.map(\.title), ["180D", "180F"])
        XCTAssertEqual(groups[0].peripherals, [second])
        XCTAssertEqual(groups[1].peripherals, [first, third])
    }

    func testMissingServiceIsGroupedLastWithoutDroppingPeripherals()
    {
        let unknown = peripheral([])
        let known = peripheral(["180F"])
        let anotherUnknown = peripheral([])
        let groups = PeripheralGrouping.primaryService.groups([unknown, known, anotherUnknown])
        XCTAssertEqual(groups.map(\.title), ["180F", "No Advertised Service"])
        XCTAssertEqual(groups[1].peripherals, [unknown, anotherUnknown])
        XCTAssertEqual(groups.flatMap(\.peripherals).count, 3)
    }

    func testEmptyResultsDoNotCreateEmptySections()
    {
        for grouping in PeripheralGrouping.allCases
        {
            XCTAssertTrue(grouping.groups([]).isEmpty)
        }
    }

    private func peripheral(_ services: [String]) -> PeripheralSnapshot
    {
        PeripheralSnapshot(
            id: UUID(),
            name: "Test peripheral",
            rssi: -50,
            isConnectable: true,
            services: services,
            manufacturerData: nil,
            timestamp: Date(timeIntervalSince1970: 0))
    }
}
