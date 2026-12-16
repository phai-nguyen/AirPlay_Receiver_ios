# AirPlay Receiver iOS V0.1

Research and build scaffold for iPhone-to-iPhone AirPlay screen mirroring. Target devices: iPhone 8 Plus (iOS 15.6.1) and iPhone 12 Pro Max (iOS 18.7).

**Not yet an AirPlay receiver.** The SwiftUI app publishes only a diagnostic `_airplayprobe._tcp` Bonjour service without a TCP listener. It does not advertise `_airplay._tcp`, accept AirPlay sessions or decode H.264.

## Build

Requires macOS, Xcode and XcodeGen:

```sh
xcodegen generate
xcodebuild -project AirPlayReceiver.xcodeproj -scheme AirPlayReceiver -configuration Debug -sdk iphoneos -destination 'generic/platform=iOS' CODE_SIGNING_ALLOWED=NO build
```

GitHub Actions performs unsigned compilation. This does not yield a directly installable IPA.

## Roadmap

Port UxPlay C core and crypto/plist dependencies, bridge to Swift, decode H.264 via VideoToolbox, test A11/A14. See `docs/superpowers` for spec and implementation plan.

Upstream: https://github.com/FDH2/UxPlay and https://github.com/jqssun/android-airplay-server . Review GPLv3 licensing before redistribution.
