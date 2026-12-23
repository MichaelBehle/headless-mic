// A virtual USB video device served over USB/IP, reachable on 127.0.0.1 only.
// It never delivers a picture. Its only job is to make macOS count one USB camera.
import Foundation

enum VirtualCamera {
    static let port: UInt16 = 3249
    static let busID = "camera-1"
    private static let lock = NSLock()
    nonisolated(unsafe) private static var sessions = 0
    static var connected: Bool { lock.withLock { sessions > 0 } }

    static func le16(_ v: Int) -> [UInt8] { [UInt8(v & 255), UInt8(v >> 8 & 255)] }
    static func be16(_ v: Int) -> [UInt8] { [UInt8(v >> 8 & 255), UInt8(v & 255)] }
    static func be32(_ v: UInt32) -> [UInt8] { [24, 16, 8, 0].map { UInt8(v >> $0 & 255) } }
    static func read32(_ b: [UInt8], _ o: Int) -> UInt32 { b[o..<o + 4].reduce(0) { $0 << 8 | UInt32($1) } }

    // WARNING: 1209:0001 is the pid.codes test ID (https://pid.codes/1209/0001/). It is not unique and is
    // meant for private testing only. Do not ship it in a prebuilt binary or in a real USB device.
    static let vendor = 0x1209, product = 0x0001
    static let device: [UInt8] = [18, 1] + le16(0x0200) + [0xEF, 2, 1, 64] + le16(vendor) + le16(product) + le16(0x0100) + [1, 2, 3, 1]
    static let config: [UInt8] = {
        let iface: [UInt8] = [9, 4, 0, 0, 0, 0x0E, 0x01, 0, 2]
        let header: [UInt8] = [12, 0x24, 1] + le16(0x0100) + le16(12) + [0, 0x6C, 0xDC, 2, 0]
        let body = iface + header
        return [9, 2] + le16(9 + body.count) + [1, 1, 0, 0x80, 0] + body
    }()
    static func string(_ i: Int) -> [UInt8]? {
        if i == 0 { return [4, 3, 9, 4] }
        let all = ["headless-mic", "Virtual Camera", "HM0001"]
        guard (1...all.count).contains(i) else { return nil }
        let raw = all[i - 1].utf16.flatMap { le16(Int($0)) }
        return [UInt8(raw.count + 2), 3] + raw
    }

    static func control(_ s: [UInt8]) -> [UInt8]? {
        let value = Int(s[2]) | Int(s[3]) << 8, length = Int(s[6]) | Int(s[7]) << 8
        var out: [UInt8]?
        switch (s[0], s[1]) {
        case (0x80, 6):
            switch value >> 8 {
            case 1: out = device
            case 2: out = value & 255 == 0 ? config : nil
            case 3: out = string(value & 255)
            default: out = nil
            }
        case (0x80...0x82, 0): out = [0, 0]
        case (0x80, 8): out = [1]
        case (0x81, 10): out = [0]
        case (0x00...0x02, 1), (0x00...0x02, 3), (0x00, 9), (0x01, 11): out = []
        default: out = nil
        }
        return out.map { Array($0.prefix(length)) }
    }

    static func receive(_ fd: Int32, _ n: Int) -> [UInt8]? {
        var b = [UInt8](repeating: 0, count: n), got = 0
        while got < n {
            let r = b.withUnsafeMutableBytes { recv(fd, $0.baseAddress! + got, n - got, 0) }
            if r < 0, errno == EINTR { continue }
            if r <= 0 { return nil }
            got += r
        }
        return b
    }
    static func transmit(_ fd: Int32, _ b: [UInt8]) -> Bool {
        var sent = 0
        while sent < b.count {
            let r = b.withUnsafeBytes { send(fd, $0.baseAddress! + sent, b.count - sent, 0) }
            if r < 0, errno == EINTR { continue }
            if r <= 0 { return false }
            sent += r
        }
        return true
    }
    static func pad(_ s: String, _ n: Int) -> [UInt8] { Array(s.utf8) + [UInt8](repeating: 0, count: n - s.utf8.count) }
    static var info: [UInt8] {
        pad("/headless-mic/camera", 256) + pad(busID, 32) + be32(1) + be32(1) + be32(3)
            + be16(vendor) + be16(product) + be16(0x0100) + [0xEF, 2, 1, 1, 1, 1]
    }

    static func serve(_ fd: Int32) {
        defer { close(fd) }
        guard let h = receive(fd, 8), h[0] == 1, h[1] == 0x11 else { return }
        if h[2] == 0x80, h[3] == 5 {
            _ = transmit(fd, [1, 0x11, 0, 5] + be32(0) + be32(1) + info + [0x0E, 1, 0, 0]); return
        }
        guard h[2] == 0x80, h[3] == 3, let id = receive(fd, 32) else { return }
        guard String(decoding: id.prefix { $0 != 0 }, as: UTF8.self) == busID else {
            _ = transmit(fd, [1, 0x11, 0, 3] + be32(1)); return
        }
        guard transmit(fd, [1, 0x11, 0, 3] + be32(0) + info) else { return }
        lock.withLock { sessions += 1 }
        print("\(Date()) Camera: connected")
        defer { lock.withLock { sessions -= 1 }; print("\(Date()) Camera: disconnected") }
        while let r = receive(fd, 48) {
            let seq = read32(r, 4), direction = read32(r, 12), endpoint = read32(r, 16)
            switch read32(r, 0) {
            case 1:
                let length = Int(read32(r, 24))
                guard length <= 1 << 20 else { return }
                if direction == 0, length > 0, receive(fd, length) == nil { return }
                let reply = endpoint == 0 ? control(Array(r[40..<48])) : nil
                let status = UInt32(bitPattern: reply == nil ? -32 : 0)
                let data = direction == 1 ? Array((reply ?? []).prefix(length)) : []
                let actual = UInt32(direction == 1 ? data.count : (reply == nil ? 0 : length))
                guard transmit(fd, be32(3) + be32(seq) + be32(0) + be32(0) + be32(0) + be32(status) + be32(actual)
                    + be32(0) + be32(0) + be32(0) + [UInt8](repeating: 0, count: 8) + data) else { return }
            case 2:
                guard transmit(fd, be32(4) + be32(seq) + be32(0) + be32(0) + be32(0) + be32(0) + [UInt8](repeating: 0, count: 24)) else { return }
            default: return
            }
        }
    }

    static func start() -> Bool {
        signal(SIGPIPE, SIG_IGN)
        let s = socket(AF_INET, SOCK_STREAM, 0)
        var yes: Int32 = 1
        setsockopt(s, SOL_SOCKET, SO_REUSEADDR, &yes, 4)
        var a = sockaddr_in()
        a.sin_family = sa_family_t(AF_INET); a.sin_port = port.bigEndian; a.sin_addr.s_addr = inet_addr("127.0.0.1")
        let ok = withUnsafePointer(to: &a) { $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { bind(s, $0, socklen_t(MemoryLayout<sockaddr_in>.size)) } }
        guard ok == 0, listen(s, 4) == 0 else { print("Camera: port \(port) is already in use"); close(s); return false }
        Thread.detachNewThread {
            while true {
                let c = accept(s, nil, nil)
                if c >= 0 { Thread.detachNewThread { serve(c) } } else if errno != EINTR { return }
            }
        }
        return true
    }
}
