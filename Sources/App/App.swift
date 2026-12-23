// The app: one switch, one line that says what is going on. The work is done by the background service.
import SwiftUI
import ServiceManagement

func t(_ key: String) -> String { NSLocalizedString(key, comment: "") }
let repository = "https://github.com/MichaelBehle/headless-mic"

@MainActor final class Model: ObservableObject {
    @Published private(set) var status = Status.current()
    @Published private(set) var busy = false
    @Published private(set) var failure: String?
    private var timer: Timer?
    private var startingSince: Date?
    let mustBeMoved = Switch.mustBeMoved

    init() {
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in Task { @MainActor in self?.refresh() } }
    }
    var isOn: Bool { busy ? target : status.enabled || status.needsApproval || status.running }
    private var target = false
    /// Normally ready within a few seconds. Afterwards the app says that something is wrong.
    var stuck: Bool { startingSince.map { Date().timeIntervalSince($0) > 45 } ?? false }

    func refresh() {
        Task.detached {
            let now = Status.current()
            await MainActor.run {
                self.status = now
                self.startingSince = now.state == .starting ? self.startingSince ?? Date() : nil
            }
        }
    }
    func turn(_ on: Bool) {
        target = on; busy = true; failure = nil
        Task.detached {
            var message: String?
            do { try on ? Switch.on() : Switch.off() } catch { if agent.status != .requiresApproval { message = error.localizedDescription } }
            for _ in 0..<20 where !on && Status.current().running { try? await Task.sleep(for: .milliseconds(300)) }
            let now = Status.current(), text = message
            await MainActor.run { self.status = now; self.failure = text; self.busy = false }
        }
    }
}

struct ContentView: View {
    @ObservedObject var model: Model

    private var look: (symbol: String, color: Color, title: String, hint: String) {
        if model.mustBeMoved { return ("arrow.right.circle.fill", .orange, t("move.title"), t("move.hint")) }
        if let failure = model.failure { return ("exclamationmark.triangle.fill", .orange, t("failed.title"), failure) }
        if model.busy { return ("hourglass", .secondary, t("busy.title"), t("busy.hint")) }
        if model.stuck { return ("exclamationmark.triangle.fill", .orange, t("stuck.title"), t("stuck.hint")) }
        switch model.status.state {
        case .off: return ("mic.slash.fill", .secondary, t("off.title"), t("off.hint"))
        case .needsApproval: return ("hand.raised.fill", .orange, t("approval.title"), t("approval.hint"))
        case .starting: return ("hourglass", .secondary, t("busy.title"), t("busy.hint"))
        case .unplug: return ("cable.connector", .blue, t("unplug.title"), t("unplug.hint"))
        case .searching: return ("iphone.radiowaves.left.and.right", .blue, t("searching.title"), t("searching.hint"))
        case .ready: return ("checkmark.circle.fill", .green, t("ready.title"), t("ready.hint"))
        }
    }

    var body: some View {
        let look = look
        VStack(spacing: 0) {
            Image(nsImage: NSApp.applicationIconImage).resizable().frame(width: 96, height: 96).accessibilityHidden(true)
            Text("Headless Mic").font(.title.bold()).padding(.top, 6)
            Text(t("slogan")).foregroundStyle(.secondary)

            VStack(spacing: 0) {
                Toggle(isOn: Binding(get: { model.isOn }, set: { model.turn($0) })) {
                    Text(t("switch")).font(.headline).frame(maxWidth: .infinity, alignment: .leading)
                }
                .toggleStyle(.switch).controlSize(.large).disabled(model.busy || model.mustBeMoved).padding(16)
                Divider().padding(.horizontal, 16)
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: look.symbol).font(.title2).foregroundStyle(look.color).frame(width: 30).accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(look.title).fontWeight(.semibold)
                        Text(look.hint).font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 0)
                }
                .accessibilityElement(children: .combine)
                .padding(16).frame(minHeight: 92, alignment: .top)
            }
            .background(.quaternary.opacity(0.5), in: RoundedRectangle(cornerRadius: 14))
            .padding(.top, 20)

            HStack {
                if model.status.state == .needsApproval, !model.mustBeMoved {
                    Button(t("open.login")) { SMAppService.openSystemSettingsLoginItems() }.buttonStyle(.borderedProminent)
                } else {
                    Button(t("open.sound")) { open("x-apple.systempreferences:com.apple.Sound-Settings.extension?input") }
                }
                Spacer()
                Button(t("help")) { open(repository + "#faq") }
            }
            .padding(.top, 16)
            Text(t("close.hint")).font(.caption).foregroundStyle(.secondary).padding(.top, 14)
        }
        .padding(24).frame(width: 420)
    }
}

@MainActor func open(_ address: String) { if let url = URL(string: address) { NSWorkspace.shared.open(url) } }

@MainActor func showAbout() {
    let centered = NSMutableParagraphStyle(); centered.alignment = .center
    let credits = NSMutableAttributedString(string: t("about") + "\n\n", attributes: [.font: NSFont.systemFont(ofSize: 11), .foregroundColor: NSColor.labelColor])
    for (title, link) in [("MacUSBIP · Tarek Wasfy", "https://github.com/tarekwasfy01/MacUSBIP"), ("headless-mic · GitHub", repository)] {
        credits.append(NSAttributedString(string: title + "\n", attributes: [.font: NSFont.systemFont(ofSize: 11), .link: URL(string: link)!]))
    }
    credits.addAttribute(.paragraphStyle, value: centered, range: NSRange(location: 0, length: credits.length))
    NSApp.orderFrontStandardAboutPanel(options: [.credits: credits])
}

final class Delegate: NSObject, NSApplicationDelegate {
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }
}

@main struct HeadlessMicApp: App {
    @NSApplicationDelegateAdaptor(Delegate.self) private var delegate
    @StateObject private var model = Model()
    var body: some Scene {
        Window("Headless Mic", id: "main") { ContentView(model: model) }
            .windowResizability(.contentSize)
            .commands {
                CommandGroup(replacing: .appInfo) { Button(t("about.menu")) { showAbout() } }
                CommandGroup(replacing: .help) {
                    Button(t("help")) { open(repository + "#faq") }
                    Button(t("report")) { open(repository + "/issues") }
                    Button(t("licenses")) { if let url = Bundle.main.url(forResource: "Licenses", withExtension: "txt") { NSWorkspace.shared.open(url) } }
                }
            }
    }
}
