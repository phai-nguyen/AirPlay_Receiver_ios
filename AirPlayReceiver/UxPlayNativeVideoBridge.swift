import Foundation

/// C-callable boundary for UxPlay's raop_callbacks_t.video_process.
/// The native owner must retain the adapter while callbacks are possible,
/// pass its opaque pointer as cls, and stop/join native threads before release.
/// UxPlay owns data only until this callback returns; receive copies synchronously.
@_cdecl("airplay_receiver_uxplay_video_process")
func airplay_receiver_uxplay_video_process(
    _ context: UnsafeMutableRawPointer?,
    _ bytes: UnsafePointer<UInt8>?,
    _ length: Int32,
    _ isH265: Bool,
    _ localNTPNanoseconds: UInt64
) -> Int32 {
    guard let context = context else { return -1 }
    guard length > 0 else { return -2 }
    let adapter = Unmanaged<UxPlayVideoCallbackAdapter>
        .fromOpaque(context).takeUnretainedValue()
    do {
        try adapter.receive(data: bytes,
                            length: Int(length),
                            isH265: isH265,
                            localNTPNanoseconds: localNTPNanoseconds)
        return 0
    } catch {
        return -3
    }
}
