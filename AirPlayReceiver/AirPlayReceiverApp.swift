import SwiftUI

@main
struct AirPlayReceiverApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "airplayvideo")
                .font(.system(size: 64))
            Text("AirPlay Receiver V0.1")
                .font(.title2)
            Text("Bootstrap only — AirPlay protocol and H.264 receiver not yet integrated.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
        }
        .padding()
    }
}
