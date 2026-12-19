import XCTest
@testable import AirPlayReceiver

final class UxPlayCallbackContextTests: XCTestCase {
    func testContextRetainsAdapterUntilExplicitShutdown() {
        weak var weakAdapter: UxPlayVideoCallbackAdapter?
        var context: UxPlayCallbackContext?
        autoreleasepool {
            let adapter = UxPlayVideoCallbackAdapter(pipeline: AirPlayVideoPipeline())
            weakAdapter = adapter
            context = UxPlayCallbackContext(adapter: adapter)
        }
        XCTAssertNotNil(weakAdapter)
        XCTAssertNotNil(context?.opaquePointer)
        context?.stopAndRelease()
        XCTAssertNil(context?.opaquePointer)
        XCTAssertNil(weakAdapter)
        context?.stopAndRelease() // idempotent
    }

    func testNativeResetAcceptsNilContext() {
        airplay_receiver_uxplay_video_reset(nil)
    }

    func testNativeResetUsesRetainedContext() {
        let adapter = UxPlayVideoCallbackAdapter(pipeline: AirPlayVideoPipeline())
        let context = UxPlayCallbackContext(adapter: adapter)
        airplay_receiver_uxplay_video_reset(context.opaquePointer)
        context.stopAndRelease()
    }
}
