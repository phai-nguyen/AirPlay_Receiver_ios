# UxPlay → iOS receiver integration contract (V0.1)

Upstream inspected: [FDH2/UxPlay lib/raop.h](https://github.com/FDH2/UxPlay/blob/master/lib/raop.h) and [lib/stream.h](https://github.com/FDH2/UxPlay/blob/master/lib/stream.h).

## Confirmed upstream interfaces

- `raop_callbacks_t.video_process(void *cls, raop_ntp_t *ntp, video_decode_struct *data)` is the video callback.
- `video_decode_struct` includes `is_h265`, `nal_count`, `data`, `data_len`, `ntp_time_local`, and `ntp_time_remote`.
- `video_set_codec_and_size` reports codec and geometry; `video_flush`, `video_reset`, and `conn_reset` report lifecycle changes.
- UxPlay's README describes its desktop rendering through GStreamer; iOS will require replacing this rendering stage with VideoToolbox.

## Implementation boundaries

1. Vendor an audited, license-compliant UxPlay C core and its required libraries into an iOS-buildable target; preserve notices and license obligations. Do not add desktop GStreamer dependencies to the iOS application.
2. Supply a C bridge that owns `raop_t`, DNS-SD, startup/shutdown, and the callbacks above. Copy `data->data` before callback return; never retain upstream raw pointers.
3. **Verify actual video callback payload framing** before passing it to `AirPlayVideoPipeline.receiveAnnexBAccessUnit`. The upstream struct does not guarantee Annex B format or one complete access unit per callback. Handle H.265 explicitly as unsupported in V0.1.
4. Convert `ntp_time_remote` / `ntp_time_local` to a monotonic `CMTime` using verified upstream timebase; do not assume these are milliseconds.
5. Queue all video state changes and decode calls serially; on flush/reset, clear the pipeline and wait for new SPS/PPS and IDR.
6. Advertise valid `_airplay._tcp` and `_raop._tcp` Bonjour records with actual UxPlay capabilities and ports, not placeholder service TXT records. Test local network permissions on both iOS 15 and iOS 18.
7. Validate end-to-end mirroring from an actual sender before declaring AirPlay functional.

## Acceptance tests

- C core compiles for iPhone arm64 and Simulator, with no missing desktop-only symbols.
- App advertises valid services and is discoverable in the iPhone Screen Mirroring picker.
- Pairing/session startup works and logs remote connection lifecycle.
- Captured callback bytes are verified, converted to AVCC and decoded by VideoToolbox.
- Video appears on the receiving iPhone; reset/reconnect works; no audio requirement for V0.1.

**Current status:** CI builds Swift pipeline and passes unit tests only. No UxPlay C core, Bonjour advertiser, real network session, or installable signed IPA has been integrated.
