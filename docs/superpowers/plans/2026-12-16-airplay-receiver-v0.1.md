# AirPlay Receiver V0.1 Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build an iOS AirPlay H.264 mirroring receiver for A11 and A14.

**Architecture:** SwiftUI front-end; C UxPlay transport and pairing; VideoToolbox hardware decoder. Start with independently testable Bonjour probe and compile checks.

**Tech Stack:** SwiftUI, Foundation, Network/Bonjour, UxPlay C, OpenSSL, libplist, VideoToolbox, XcodeGen, GitHub Actions.

**Spec:** docs/superpowers/specs/2026-12-16-airplay-receiver-v0.1.md

## Global Constraints
- iOS 15+, ARM64 iPhone; no real AirPlay advertisement before listener implementation.
- No audio/background work in V0.1.
- No false PASS claims.

## Review Focus
- Local network denied: surface failure rather than claiming published.
- Repeated start/stop: avoid duplicate service registration.
- Network switching: stop stale services.
- Invalid H.264 SPS/PPS: decoder must not crash.
- Sender disconnect: release session and allow reconnect.

---

### Task 1: iOS scaffold and build gate
**Files:** project.yml, App/AirPlayReceiverApp.swift, Core/DiscoveryProbe.swift, App/Info.plist, .github/workflows/build.yml
**Interfaces:** DiscoveryProbe.start(), stop(), status, running
- [ ] Add minimal SwiftUI shell with accurate prototype status.
- [ ] Add isolated Bonjour probe with non-AirPlay service type.
- [ ] Generate project with XcodeGen and compile unsigned for iOS arm64.
- [ ] Record actual GitHub Actions result and fix any errors.

### Task 2: Port UxPlay core
**Files:** Vendor/UxPlay (future), Core/AirPlayBridge (future), build integration.
**Interfaces:** start/stop receiver; report handshake/session diagnostics.
- [ ] Pin upstream commit and review GPLv3 obligations.
- [ ] Cross-compile required C dependencies for arm64 iOS.
- [ ] Build receiver library without JNI, GStreamer or Android MediaCodec.
- [ ] Run protocol tests and verify link on macOS runner.

### Task 3: H.264 rendering
**Files:** Core/H264Decoder.swift (future), Core/ReceiverRenderer.swift (future).
**Interfaces:** accept H.264 access units, timestamps and SPS/PPS.
- [ ] Write failing tests for NAL parsing and malformed parameter sets.
- [ ] Implement VTDecompressionSession and surface decoded frames.
- [ ] Test portrait/landscape, disconnect, reconfigure.

### Task 4: Device acceptance
**Files:** Tests/device-test-matrix.md (future)
- [ ] Test A11 iOS 15.6.1 and A14 iOS 18.7.
- [ ] Capture sender/receiver logs, FPS, delay and reconnect.
- [ ] Publish signed installable artifact only after build and signing requirements are met.
