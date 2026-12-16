import Foundation
import Combine

/// A diagnostic Bonjour service, NOT an AirPlay receiver.
final class DiscoveryProbe: NSObject, ObservableObject, NetServiceDelegate {
    @Published private(set) var status = "Chưa bắt đầu"
    @Published private(set) var running = false
    private var service: NetService?

    func start() {
        guard !running else { return }
        let next = NetService(domain: "local.", type: "_airplayprobe._tcp.", name: "AirPlay iOS V0.1 Probe", port: 7000)
        next.delegate = self
        service = next
        running = true
        status = "Đang thử công bố Bonjour..."
        next.publish()
    }

    func stop() {
        service?.stop()
        service = nil
        running = false
        status = "Đã dừng"
    }

    func netServiceDidPublish(_ sender: NetService) {
        guard sender === service else { return }
        status = "Đã công bố Bonjour: \(sender.name) (chưa có máy chủ TCP)"
    }

    func netService(_ sender: NetService, didNotPublish errorDict: [String: NSNumber]) {
        guard sender === service else { return }
        status = "Bonjour lỗi: \(errorDict)"
        running = false
        service = nil
    }
}
