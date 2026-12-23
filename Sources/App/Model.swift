// State of the app. The microphone itself is run by the background service, so it keeps working without the app.
import CoreAudio
import SwiftUI
import ServiceManagement

func t(_ key: String) -> String { NSLocalizedString(key, comment: "") }
let repository = "https://github.com/MichaelBehle/headless-mic"

@MainActor final class Model: ObservableObject {
    @Published private(set) var status = Status.current()
    @Published private(set) var busy = false
    @Published private(set) var failure: String?
    @Published var newVersion: String?
    @Published private(set) var opensAtLogin = SMAppService.mainApp.status == .enabled
    @Published var showsMenuBarIcon = UserDefaults.standard.object(forKey: "showsMenuBarIcon") as? Bool ?? true {
        didSet { UserDefaults.standard.set(showsMenuBarIcon, forKey: "showsMenuBarIcon") }
    }
    @Published var checksForUpdates = UserDefaults.standard.object(forKey: "checksForUpdates") as? Bool ?? true {
        didSet { UserDefaults.standard.set(checksForUpdates, forKey: "checksForUpdates") }
    }
    /// Checks every second while a window is open and rarely in the menu bar.
    var windowVisible = true { didSet { schedule(); refresh() } }
    let mustBeMoved = Switch.mustBeMoved
    private var timer: Timer?
    private var startingSince: Date?
    private var target = false

    init() {
        schedule()
        var a = addr(kAudioHardwarePropertyDevices)
        AudioObjectAddPropertyListenerBlock(sys, &a, .main) { [weak self] _, _ in Task { @MainActor in self?.refresh() } }
    }
    private func schedule() {
        timer?.invalidate()
        let t = Timer(timeInterval: windowVisible ? 1 : 10, repeats: true) { [weak self] _ in Task { @MainActor in self?.refresh() } }
        t.tolerance = windowVisible ? 0.2 : 3
        RunLoop.main.add(t, forMode: .common); timer = t
    }

    var isOn: Bool { busy ? target : status.enabled || status.needsApproval || status.running }
    /// Normally ready within a few seconds. Afterwards the app says that something is wrong.
    var stuck: Bool { startingSince.map { Date().timeIntervalSince($0) > 45 } ?? false }

    func refresh() {
        Task.detached {
            let now = Status.current(), login = SMAppService.mainApp.status == .enabled
            await MainActor.run {
                self.status = now; self.opensAtLogin = login
                self.startingSince = now.state == .starting ? self.startingSince ?? Date() : nil
            }
        }
    }
    func turn(_ on: Bool) {
        target = on; busy = true; failure = nil
        // The first time, the app also joins the login items, so its menu bar icon is there after a restart.
        if on, !UserDefaults.standard.bool(forKey: "wasTurnedOn") {
            UserDefaults.standard.set(true, forKey: "wasTurnedOn"); setOpensAtLogin(true)
        }
        Task.detached {
            var message: String?
            do { try on ? Switch.on() : Switch.off() } catch { if agent.status != .requiresApproval { message = error.localizedDescription } }
            for _ in 0..<20 where !on && Status.current().running { try? await Task.sleep(for: .milliseconds(300)) }
            let now = Status.current(), text = message
            await MainActor.run { self.status = now; self.failure = text; self.busy = false }
        }
    }
    func setOpensAtLogin(_ on: Bool) {
        do { try on ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister() } catch { NSLog("Login item: %@", error.localizedDescription) }
        opensAtLogin = SMAppService.mainApp.status == .enabled
    }

    var look: (symbol: String, color: Color, title: String, hint: String) {
        if mustBeMoved { return ("arrow.right.circle.fill", .orange, t("move.title"), t("move.hint")) }
        if let failure = failure { return ("exclamationmark.triangle.fill", .orange, t("failed.title"), failure) }
        if busy { return ("hourglass", .secondary, t("busy.title"), t("busy.hint")) }
        if stuck { return ("exclamationmark.triangle.fill", .orange, t("stuck.title"), t("stuck.hint")) }
        switch status.state {
        case .off: return ("mic.slash.fill", .secondary, t("off.title"), t("off.hint"))
        case .needsApproval: return ("hand.raised.fill", .orange, t("approval.title"), t("approval.hint"))
        case .starting: return ("hourglass", .secondary, t("busy.title"), t("busy.hint"))
        case .unplug: return ("cable.connector", .blue, t("unplug.title"), t("unplug.hint"))
        case .searching: return ("iphone.radiowaves.left.and.right", .blue, t("searching.title"), t("searching.hint"))
        case .ready: return ("checkmark.circle.fill", .green, t("ready.title"), t("ready.hint"))
        }
    }
    var menuBarSymbol: String {
        if stuck || failure != nil || mustBeMoved { return "exclamationmark.triangle" }
        switch status.state {
        case .off: return "mic.slash"
        case .ready: return "mic.fill"
        default: return "mic"
        }
    }
}
