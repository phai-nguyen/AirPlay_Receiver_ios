import XCTest
@testable import AirPlayReceiver

final class UxPlayNativeVideoBridgeTests: XCTestCase {
    func testRejectsMissingContext() {
        XCTAssertEqual(airplay_receiver_uxplay_video_process(nil, nil, 1, false, 0), -1)
    }

    func testRejectsInvalidLengthWithoutDereference() {
        let adapter = UxPlayVideoCallbackAdapter(pipeline: AirPlayVideoPipeline())
        let context = Unmanaged.passUnretained(adapter).toOpaque()
        XCTAssertEqual(airplay_receiver_uxplay_video_process(context, nil, 0, false, 0), -2)
        XCTAssertEqual(airplay_receiver_uxplay_video_process(context, nil, -1, false, 0), -2)
    }

    func testRejectsHEVCAndNullBuffer() {
        let adapter = UxPlayVideoCallbackAdapter(pipeline: AirPlayVideoPipeline())
        let context = Unmanaged.passUnretained(adapter).toOpaque()
        let bytes: [UInt8] = [0, 0, 0, 1, 0x65, 0x88]
        bytes.withUnsafeBufferPointer { buffer in
            XCTAssertEqual(airplay_receiver_uxplay_video_process(
                context, buffer.baseAddress, Int32(buffer.count), true, 0), -3)
        }
        XCTAssertEqual(airplay_receiver_uxplay_video_process(context, nil, 5, false, 0), -3)
    }
}
