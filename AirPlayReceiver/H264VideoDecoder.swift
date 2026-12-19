import Foundation
import CoreMedia
import CoreVideo
import VideoToolbox

/// Video-only decoding stage. Network transport and AirPlay pairing are not implemented here.
/// Input must be a complete H.264 access unit with length-prefixed NAL units (AVCC).
final class H264VideoDecoder {
    enum DecoderError: Error {
        case invalidParameterSets
        case formatCreation(OSStatus)
        case sessionCreation(OSStatus)
        case invalidAccessUnit
        case sampleCreation(OSStatus)
        case decode(OSStatus)
    }

    var onFrame: ((CVPixelBuffer, CMTime) -> Void)?
    private var format: CMVideoFormatDescription?
    private var session: VTDecompressionSession?

    func configure(sps: Data, pps: Data) throws {
        guard !sps.isEmpty, !pps.isEmpty else { throw DecoderError.invalidParameterSets }
        invalidate()
        var description: CMFormatDescription?
        let status = sps.withUnsafeBytes { spsBytes in
            pps.withUnsafeBytes { ppsBytes in
                let pointers: [UnsafePointer<UInt8>] = [
                    spsBytes.bindMemory(to: UInt8.self).baseAddress!,
                    ppsBytes.bindMemory(to: UInt8.self).baseAddress!
                ]
                let sizes = [sps.count, pps.count]
                return pointers.withUnsafeBufferPointer { pointerBuffer in
                    sizes.withUnsafeBufferPointer { sizeBuffer in
                        CMVideoFormatDescriptionCreateFromH264ParameterSets(
                            allocator: kCFAllocatorDefault,
                            parameterSetCount: 2,
                            parameterSetPointers: pointerBuffer.baseAddress!,
                            parameterSetSizes: sizeBuffer.baseAddress!,
                            nalUnitHeaderLength: 4,
                            formatDescriptionOut: &description
                        )
                    }
                }
            }
        }
        guard status == noErr, let videoFormat = description else {
            throw DecoderError.formatCreation(status)
        }
        format = videoFormat
        var callback = VTDecompressionOutputCallbackRecord(
            decompressionOutputCallback: { refcon, _, status, _, imageBuffer, presentationTimeStamp, _ in
                guard status == noErr,
                      let refcon = refcon,
                      let imageBuffer = imageBuffer else { return }
                let decoder = Unmanaged<H264VideoDecoder>.fromOpaque(refcon).takeUnretainedValue()
                decoder.onFrame?(imageBuffer, presentationTimeStamp)
            },
            decompressionOutputRefCon: Unmanaged.passUnretained(self).toOpaque()
        )
        let attributes: [CFString: Any] = [
            kCVPixelBufferPixelFormatTypeKey: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange,
            kCVPixelBufferIOSurfacePropertiesKey: [:] as [String: Any]
        ]
        var newSession: VTDecompressionSession?
        let createStatus = VTDecompressionSessionCreate(
            allocator: kCFAllocatorDefault,
            formatDescription: videoFormat,
            decoderSpecification: nil,
            imageBufferAttributes: attributes as CFDictionary,
            outputCallback: &callback,
            decompressionSessionOut: &newSession
        )
        guard createStatus == noErr, let newSession = newSession else {
            throw DecoderError.sessionCreation(createStatus)
        }
        session = newSession
    }

    /// AVCC data: [4-byte big-endian NAL length][NAL bytes] repeated.
    func decode(avccAccessUnit: Data, pts: CMTime) throws {
        guard let format = format, let session = session, !avccAccessUnit.isEmpty else {
            throw DecoderError.invalidAccessUnit
        }
        var offset = 0
        while offset < avccAccessUnit.count {
            guard avccAccessUnit.count - offset >= 4 else { throw DecoderError.invalidAccessUnit }
            let length = avccAccessUnit[offset..<(offset + 4)].reduce(UInt32(0)) {
                ($0 << 8) | UInt32($1)
            }
            offset += 4
            guard length > 0, Int(length) <= avccAccessUnit.count - offset else {
                throw DecoderError.invalidAccessUnit
            }
            offset += Int(length)
        }
        var block: CMBlockBuffer?
        let blockStatus = CMBlockBufferCreateWithMemoryBlock(
            allocator: kCFAllocatorDefault,
            memoryBlock: nil,
            blockLength: avccAccessUnit.count,
            blockAllocator: nil,
            customBlockSource: nil,
            offsetToData: 0,
            dataLength: avccAccessUnit.count,
            flags: 0,
            blockBufferOut: &block
        )
        guard blockStatus == noErr, let block = block else {
            throw DecoderError.sampleCreation(blockStatus)
        }
        let copyStatus = avccAccessUnit.withUnsafeBytes { bytes -> OSStatus in
            guard let base = bytes.baseAddress else { return -1 }
            return CMBlockBufferReplaceDataBytes(
                with: base, blockBuffer: block, offsetIntoDestination: 0,
                dataLength: avccAccessUnit.count
            )
        }
        guard copyStatus == noErr else { throw DecoderError.sampleCreation(copyStatus) }
        var timing = CMSampleTimingInfo(duration: .invalid, presentationTimeStamp: pts, decodeTimeStamp: .invalid)
        var size = avccAccessUnit.count
        var sample: CMSampleBuffer?
        let sampleStatus = CMSampleBufferCreateReady(
            allocator: kCFAllocatorDefault, dataBuffer: block, formatDescription: format,
            sampleCount: 1, sampleTimingEntryCount: 1, sampleTimingArray: &timing,
            sampleSizeEntryCount: 1, sampleSizeArray: &size, sampleBufferOut: &sample
        )
        guard sampleStatus == noErr, let sample = sample else {
            throw DecoderError.sampleCreation(sampleStatus)
        }
        var flags = VTDecodeInfoFlags()
        let decodeStatus = VTDecompressionSessionDecodeFrame(
            session, sampleBuffer: sample, flags: [], frameRefcon: nil, infoFlagsOut: &flags
        )
        guard decodeStatus == noErr else { throw DecoderError.decode(decodeStatus) }
    }

    func invalidate() {
        if let session = session {
            VTDecompressionSessionWaitForAsynchronousFrames(session)
            VTDecompressionSessionInvalidate(session)
        }
        session = nil
        format = nil
    }

    deinit { invalidate() }
}
