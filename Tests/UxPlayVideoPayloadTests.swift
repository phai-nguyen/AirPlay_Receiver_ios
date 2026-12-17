import XCTest
@testable import AirPlayReceiver

final class UxPlayVideoPayloadTests: XCTestCase {
    func testAcceptsThreeByteAnnexB() throws {
        let bytes = Data([0, 0, 1, 0x65, 0x88])
        XCTAssertEqual(try UxPlayVideoPayload.annexB(bytes, isH265: false), bytes)
    }

    func testAcceptsFourByteAnnexB() throws {
        let bytes = Data([0, 0, 0, 1, 0x67, 0x42])
        XCTAssertEqual(try UxPlayVideoPayload.annexB(bytes, isH265: false), bytes)
    }

    func testRejectsHEVC() {
        XCTAssertThrowsError(try UxPlayVideoPayload.annexB(Data([0, 0, 1, 0x65]), isH265: true))
    }

    func testRejectsAVCCAndEmptyData() {
        XCTAssertThrowsError(try UxPlayVideoPayload.annexB(Data([0, 0, 0, 2, 0x65, 0x88]), isH265: false))
        XCTAssertThrowsError(try UxPlayVideoPayload.annexB(Data(), isH265: false))
    }
}
