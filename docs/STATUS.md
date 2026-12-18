# AirPlay Receiver iOS — V0.1 development status

## Verified CI milestone
GitHub Actions run #19 (50053129144), commit b45fce8fbfb7678ded6aead9d5b38a6398656dcf: SUCCESS.
The workflow generated the Xcode project, built for iOS Simulator and unsigned iOS device, ran H.264/UxPlayVideoPayload XCTest, and uploaded test results.

## Implemented Swift components
- H264AnnexB: parse Annex B NAL units and convert to AVCC.
- H264VideoDecoder: VideoToolbox H.264 decompression.
- AirPlayVideoPipeline: accept complete Annex B access units, configure SPS/PPS and deliver decoded frames.
- UxPlayVideoPayload: reject unsupported HEVC, empty and non-Annex-B payloads.
- Unit tests and CI build/test workflow.

## Not implemented / not verified
- Native UxPlay C library integration and its iOS-compatible dependencies.
- Bonjour/mDNS advertisement, pairing, RTSP session and AirPlay mirroring transport.
- Actual UxPlay callback into AirPlayVideoPipeline.
- On-device display, reconnect, end-to-end AirPlay testing and installable IPA.
CI SUCCESS only verifies the current code; it does not prove an AirPlay session works.

## Next implementation gate — UxPlay native bridge
1. Audit upstream UxPlay C source, build system, licenses and dependencies (including crypto/mDNS) for iOS.
2. Introduce a minimal Objective-C/C wrapper with an explicit callback contract: copied bytes, framing type, codec and timestamp timebase.
3. Convert callback data to complete Annex B H.264 access units; do not assume a network packet is a frame or guess NTP timestamps.
4. Feed AirPlayVideoPipeline on a serial decode queue and dispatch CVPixelBuffer output to a renderer.
5. Add tests for payload lifetime, malformed data, access-unit boundaries and reset/reconnect.
6. Verify simulator/device CI, then perform on-device discovery/pairing/mirroring tests with logs before publishing IPA.
