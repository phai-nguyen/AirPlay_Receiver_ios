import XCTest
@testable import AirPlayReceiver

final class UxPlayVideoCallbackAdapterTests: XCTestCase {
    func testRejectsInvalidPointerAndLength() {
        let adapter = UxPlayVideoCallbackAdapter(pipeline: AirPlayVideoPipeline())
        XCTAssertThrowsError(try adapter.receive(data: nil, length: 1, isH265: false, localNTPNanoseconds: 0))
        XCTAssertThrowsError(try adapter.receive(data: nil, length: 0, isH265: false, localNTPNanoseconds: 0))
        XCTAssertThrowsError(try adapter.receive(data: nil, length: 32 * 1024 * 1024 + 1, isH265: false, localNTPNanoseconds: 0))
    }

    func testRejectsUnsupportedHEVCBeforeDispatch() {
        let adapter = UxPlayVideoCallbackAdapter(pipeline: AirPlayVideoPipeline())
        let bytes: [UInt8] = [0, 0, 0, 1, 0x65, 0x88]
        bytes.withUnsafeBufferPointer { buffer in
            XCTAssertThrowsError(try adapter.receive(data: buffer.baseAddress,
                                                      length: buffer.count,
                                                      isH265: true,
                                                      localNTPNanoseconds: 0))
        }
    }
}
