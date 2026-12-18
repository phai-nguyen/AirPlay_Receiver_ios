import Foundation
import CoreMedia
import CoreVideo

/// Boundary between a future AirPlay transport callback and VideoToolbox.
/// Call once per complete H.264 Annex B access unit, not once per TCP packet.
final class AirPlayVideoPipeline {
    enum PipelineError: Error { case missingParameterSets }

    private let decoder: H264VideoDecoder
    private var sps: Data?
    private var pps: Data?
    private var configuredSPS: Data?
    private var configuredPPS: Data?

    init(decoder: H264VideoDecoder = H264VideoDecoder()) {
        self.decoder = decoder
    }

    var onFrame: ((CVPixelBuffer, CMTime) -> Void)? {
        get { decoder.onFrame }
        set { decoder.onFrame = newValue }
    }

    func receiveAnnexBAccessUnit(_ data: Data, pts: CMTime) throws {
        let units = try H264AnnexB.nalUnits(data)
        for unit in units {
            switch unit.first.map({ $0 & 0x1f }) {
            case 7: sps = unit
            case 8: pps = unit
            default: break
            }
        }

        guard let sps = sps, let pps = pps else {
            throw PipelineError.missingParameterSets
        }
        if sps != configuredSPS || pps != configuredPPS {
            try decoder.configure(sps: sps, pps: pps)
            configuredSPS = sps
            configuredPPS = pps
        }

        // SPS/PPS and access-unit delimiter are metadata, not pictures.
        let pictures = units.filter {
            guard let header = $0.first else { return false }
            let type = header & 0x1f
            return type == 1 || type == 5
        }
        guard !pictures.isEmpty else { return }
        let avcc = pictures.reduce(into: Data()) { output, nal in
            let n = UInt32(nal.count)
            output.append(contentsOf: [UInt8((n >> 24) & 255), UInt8((n >> 16) & 255), UInt8((n >> 8) & 255), UInt8(n & 255)])
            output.append(nal)
        }
        try decoder.decode(avccAccessUnit: avcc, pts: pts)
    }

    func reset() {
        decoder.invalidate()
        sps = nil
        pps = nil
        configuredSPS = nil
        configuredPPS = nil
    }
}
