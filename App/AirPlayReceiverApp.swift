import SwiftUI

@main
struct AirPlayReceiverApp: App {
    var body: some Scene {
        WindowGroup {
            ReceiverView()
        }
    }
}

struct ReceiverView: View {
    @StateObject private var probe = DiscoveryProbe()

    var body: some View {
        VStack(spacing: 18) {
            Text("AirPlay Receiver V0.1").font(.title2).bold()
            Text("iOS 15+ · ARM64 · Prototype").font(.caption)
            Text(probe.status).multilineTextAlignment(.center)
            Button(probe.running ? "Dừng Bonjour" : "Thử nghiệm Bonjour") {
                if probe.running { probe.stop() } else { probe.start() }
            }
            .buttonStyle(.borderedProminent)
            Text("Chưa nhận phản chiếu AirPlay. Chế độ này chỉ kiểm tra việc công bố dịch vụ Bonjour.")
                .font(.footnote)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}
