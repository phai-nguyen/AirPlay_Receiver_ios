# AirPlay Receiver iOS V0.1 — design

## Goal
Receive iPhone AirPlay screen mirroring (H.264) on iPhone 8 Plus iOS 15.6.1 and iPhone 12 Pro Max iOS 18.7.

## Architecture
SwiftUI shell hosts a future C-based UxPlay receiver, Bonjour discovery and AirPlay session handling. H.264 access units will feed VideoToolbox; the first integration milestone is an unsigned ARM64 iOS build and a deliberately non-AirPlay Bonjour diagnostic. Audio and background service are out of scope.

## Constraints
- iOS 15.0 minimum; iPhone-only ARM64.
- Keep main untouched until build verification.
- Never advertise _airplay._tcp until a functioning AirPlay protocol listener exists.
- No claim of actual mirroring without device logs.
- UxPlay and upstream dependencies have GPLv3 and other licensing implications: review before redistribution.

## Stages
1. Compileable iOS scaffold and local-network probe.
2. Build UxPlay and required crypto/plist dependencies for arm64 iOS.
3. Connect real AirPlay discovery, pairing and session.
4. Decode H.264 with VideoToolbox and display frames.
5. Test both iPhones, log FPS, connection errors, latency and reconnect.
