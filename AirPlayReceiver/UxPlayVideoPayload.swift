import Foundation

/// Validates a copied UxPlay video callback payload before it reaches VideoToolbox.
/// UxPlay's callback must copy its buffer into Data before returning.
/// This adapter does not infer NAL framing or NTP timebase.
enum UxPlayVideoPayload {
    enum PayloadError: Error, Equatable {
        case unsupportedHEVC
        case emptyPayload
        case unsupportedFraming
    }

    /// Only verified Annex B buffers are accepted. RTP, AVCC and encrypted
    /// payloads must be handled explicitly by the future native bridge.
    static func annexB(_ bytes: Data, isH265: Bool) throws -> Data {
        guard !isH265 else { throw PayloadError.unsupportedHEVC }
        guard !bytes.isEmpty else { throw PayloadError.emptyPayload }
        // Accept a standard 3-byte or 4-byte start code, allowing Annex B
        // zero_byte padding at the beginning.
        let firstNonZero = bytes.firstIndex(where: { $0 != 0 })
        guard let firstNonZero = firstNonZero,
              bytes[firstNonZero] == 1,
              firstNonZero >= 2,
              firstNonZero <= 3,
              bytes.count > firstNonZero + 1 else {
            throw PayloadError.unsupportedFraming
        }
        _ = try H264AnnexB.nalUnits(bytes)
        return bytes
    }
}
