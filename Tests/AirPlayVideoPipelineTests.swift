import XCTest
import CoreMedia
@testable import AirPlayReceiver

final class AirPlayVideoPipelineTests: XCTestCase {
    func testRejectsVideoBeforeSPSPPS() {
        let pipeline = AirPlayVideoPipeline()
        let idr = Data([0, 0, 0, 1, 0x65, 0x88])
        XCTAssertThrowsError(try pipeline.receiveAnnexBAccessUnit(idr, pts: .zero)) { error in
            guard case AirPlayVideoPipeline.PipelineError.missingParameterSets = error else {
                return XCTFail("Expected missingParameterSets, got \(error)")
            }
        }
    }

    func testRejectsMalformedAnnexB() {
        let pipeline = AirPlayVideoPipeline()
        XCTAssertThrowsError(try pipeline.receiveAnnexBAccessUnit(Data([1, 2, 3]), pts: .zero))
    }
}
