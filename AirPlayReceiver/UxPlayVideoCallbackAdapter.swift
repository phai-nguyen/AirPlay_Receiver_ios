import Foundation
import CoreMedia

/// Swift-side boundary for UxPlay's video_process callback.
/// Upstream frees video_decode_struct.data immediately after callback returns.
/// Always copy bytes synchronously before dispatching to another queue.
final class UxPlayVideoCallbackAdapter {
    enum CallbackError: Error, Equatable {
        case invalidLength
        case invalidPointer
    }

    private let pipeline: AirPlayVideoPipeline
    private let decodeQueue = DispatchQueue(label: "org.airplayreceiver.uxplay.video.decode")
    var onError: ((Error) -> Void)?

    init(pipeline: AirPlayVideoPipeline) {
        self.pipeline = pipeline
    }

    /// Called synchronously from a future native C callback.
    /// localNTPNanoseconds is already converted by UxPlay to nanoseconds;
    /// do not reinterpret it as raw 64-bit NTP fixed-point time.
    func receive(data pointer: UnsafePointer<UInt8>?,
                 length: Int,
                 isH265: Bool,
                 localNTPNanoseconds: UInt64) throws {
        guard length > 0, length <= 32 * 1024 * 1024 else {
            throw CallbackError.invalidLength
        }
        guard let pointer = pointer else { throw CallbackError.invalidPointer }
        let copied = Data(bytes: pointer, count: length)
        let annexB = try UxPlayVideoPayload.annexB(copied, isH265: isH265)
        // UxPlay timestamps are nanoseconds in its local time domain.
        // Preserve that timebase; synchronize with display clock separately.
        let pts = CMTime(value: Int64(clamping: localNTPNanoseconds),
                         timescale: 1_000_000_000)
        decodeQueue.async { [weak self] in
            guard let self = self else { return }
            do {
                try self.pipeline.receiveAnnexBAccessUnit(annexB, pts: pts)
            } catch {
                self.onError?(error)
            }
        }
    }

    func reset() {
        decodeQueue.async { [weak self] in self?.pipeline.reset() }
    }
}
