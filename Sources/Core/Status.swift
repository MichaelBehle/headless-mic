// What is running right now. Read from the system itself, so the app and the command line tool always agree.
import CoreAudio
import Foundation
import IOKit
import ServiceManagement

let agentLabel = "io.github.michaelbehle.headless-mic.agent"
var agent: SMAppService { .agent(plistName: agentLabel + ".plist") }
let appVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "development"

struct Status {
    enum State: String { case off, needsApproval, starting, unplug, searching, ready }
    var enabled, needsApproval, running, cable: Bool
    var phone: String?

    var state: State {
        if needsApproval { return .needsApproval }
        if !enabled, !running { return .off }
        if !running { return .starting }
        if cable { return .unplug }
        return phone == nil ? .searching : .ready
    }

    static func current() -> Status {
        let usb = usbDevices(), audio = devices(), service = agent.status
        return Status(
            enabled: service == .enabled,
            needsApproval: service == .requiresApproval,
            running: usb.contains { $0.serial == "HM0001" } && audio.contains { text($0, kAudioDevicePropertyDeviceUID) == silentInputUID },
            cable: usb.contains { $0.vendor == 0x05AC && $0.name.localizedCaseInsensitiveContains("iPhone") },
            phone: audio.first(where: isPhone).map { text($0, kAudioObjectPropertyName) })
    }
}

func usbDevices() -> [(name: String, vendor: Int, serial: String)] {
    var iterator: io_iterator_t = 0
    guard IOServiceGetMatchingServices(kIOMainPortDefault, IOServiceMatching("IOUSBHostDevice"), &iterator) == KERN_SUCCESS else { return [] }
    defer { IOObjectRelease(iterator) }
    var found: [(String, Int, String)] = []
    while case let device = IOIteratorNext(iterator), device != 0 {
        defer { IOObjectRelease(device) }
        func value(_ key: String) -> Any? { IORegistryEntryCreateCFProperty(device, key as CFString, kCFAllocatorDefault, 0)?.takeRetainedValue() }
        found.append((value("USB Product Name") as? String ?? "", value("idVendor") as? Int ?? 0, value("USB Serial Number") as? String ?? ""))
    }
    return found
}

enum Switch {
    /// Disk images and quarantined copies are read-only. A login service must not point there.
    static var mustBeMoved: Bool {
        (try? Bundle.main.bundleURL.resourceValues(forKeys: [.volumeIsReadOnlyKey]).volumeIsReadOnly) ?? false
    }
    /// After an update, macOS keeps the old service running or does not load the new one.
    static var needsRestart: Bool {
        agent.status == .enabled && (!Status.current().running || UserDefaults.standard.string(forKey: "serviceVersion") != appVersion)
    }
    static func on() throws {
        if needsRestart {
            try? agent.unregister()
            for _ in 0..<20 where Status.current().running { Thread.sleep(forTimeInterval: 0.3) }
        }
        if agent.status != .enabled { try agent.register() }
        // macOS remembers the signature of the previous copy. A copy signed differently only starts after registering twice.
        for _ in 0..<20 where agent.status == .enabled && !Status.current().running { Thread.sleep(forTimeInterval: 0.5) }
        if agent.status == .enabled, !Status.current().running {
            try agent.unregister(); Thread.sleep(forTimeInterval: 1); try agent.register()
        }
    }
    static func off() throws { if agent.status != .notRegistered, agent.status != .notFound { try agent.unregister() } }
}
