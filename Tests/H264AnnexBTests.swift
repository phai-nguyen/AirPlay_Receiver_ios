import XCTest
@testable import AirPlayReceiver

final class H264AnnexBTests: XCTestCase {
    func testMixedStartCodesAndParameterSets() throws {
        let annexB = Data([0,0,0,1,0x67,0x42,0,0,1,0x68,0xce,0,0,1,0x65,0x88])
        let units = try H264AnnexB.nalUnits(annexB)
        XCTAssertEqual(units.count, 3)
        XCTAssertEqual(try H264AnnexB.parameterSets(annexB).sps, Data([0x67,0x42]))
        XCTAssertEqual(try H264AnnexB.parameterSets(annexB).pps, Data([0x68,0xce]))
        XCTAssertEqual(try H264AnnexB.avcc(annexB), Data([
            0,0,0,2,0x67,0x42,0,0,0,2,0x68,0xce,0,0,0,2,0x65,0x88
        ]))
    }

    func testRejectsInvalidInput() {
        XCTAssertThrowsError(try H264AnnexB.avcc(Data([1,2,3])))
        XCTAssertThrowsError(try H264AnnexB.avcc(Data([0,0,1])))
    }
}
