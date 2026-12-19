import Foundation

/// Owns the opaque callback context while the native RAOP session is active.
/// Call stopAndRelease only after UxPlay has stopped and joined its callback threads.
/// Never release this object from within a native callback.
final class UxPlayCallbackContext {
    private var retained: UnsafeMutableRawPointer?
    private let lock = NSLock()

    init(adapter: UxPlayVideoCallbackAdapter) {
        retained = Unmanaged.passRetained(adapter).toOpaque()
    }

    var opaquePointer: UnsafeMutableRawPointer? {
        lock.lock()
        defer { lock.unlock() }
        return retained
    }

    func stopAndRelease() {
        lock.lock()
        let old = retained
        retained = nil
        lock.unlock()
        if let old = old {
            Unmanaged<UxPlayVideoCallbackAdapter>.fromOpaque(old).release()
        }
    }

    deinit {
        stopAndRelease()
    }
}

/// Must be invoked by the native UxPlay video_reset/video_flush callback,
/// with the same opaque context passed to video_process.
@_cdecl("airplay_receiver_uxplay_video_reset")
func airplay_receiver_uxplay_video_reset(_ context: UnsafeMutableRawPointer?) {
    guard let context = context else { return }
    let adapter = Unmanaged<UxPlayVideoCallbackAdapter>
        .fromOpaque(context).takeUnretainedValue()
    adapter.reset()
}
