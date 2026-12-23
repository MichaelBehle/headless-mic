// The app: a window, a menu bar item and the usual menus.
import Combine
import SwiftUI

@main @MainActor final class HeadlessMic: NSObject, NSApplicationDelegate, NSWindowDelegate, NSMenuDelegate {
    private let model = Model()
    private var item: NSStatusItem?
    private var window: NSWindow?
    private var settings: NSWindow?
    private var observers: Set<AnyCancellable> = []

    static func main() {
        let app = NSApplication.shared, delegate = HeadlessMic()
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }

    // MARK: Start, windows, quitting

    func applicationWillFinishLaunching(_ notification: Notification) { NSApp.mainMenu = mainMenu() }
    func applicationDidFinishLaunching(_ notification: Notification) {
        model.$showsMenuBarIcon.sink { [weak self] in self?.showMenuBarItem($0) }.store(in: &observers)
        model.objectWillChange.receive(on: RunLoop.main).sink { [weak self] _ in self?.updateMenuBarItem() }.store(in: &observers)
        // Opened by macOS at login: stay in the menu bar and do not show a window. The uptime covers a restart,
        // in case macOS does not say that it was a login.
        let event = NSAppleEventManager.shared().currentAppleEvent
        let atLogin = event?.eventID == kAEOpenApplication && event?.paramDescriptor(forKeyword: keyAEPropData)?.enumCodeValue == keyAELaunchedAsLogInItem
            || model.opensAtLogin && ProcessInfo.processInfo.systemUptime < 120
        if atLogin, model.showsMenuBarIcon { model.windowVisible = false } else { showWindow() }
        if model.checksForUpdates { Updates.checkQuietly(model) }
        // Give the service time to start at login, then replace one that was left behind by an update.
        DispatchQueue.main.asyncAfter(deadline: .now() + 8) { [model] in
            if !model.busy, !model.mustBeMoved, Switch.needsRestart { model.turn(true) }
        }
    }
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool { showWindow(); return true }

    @objc private func showWindow() {
        if window == nil { window = makeWindow(ContentView(model: model), title: "Headless Mic", name: "main") }
        present(window)
    }
    @objc private func showSettings() {
        if settings == nil { settings = makeWindow(SettingsView(model: model), title: t("settings.title"), name: "settings") }
        present(settings)
    }
    private func makeWindow(_ view: some View, title: String, name: String) -> NSWindow {
        let w = NSWindow(contentViewController: NSHostingController(rootView: view))
        w.title = title; w.styleMask = name == "main" ? [.titled, .closable, .miniaturizable] : [.titled, .closable]
        w.isReleasedWhenClosed = false; w.isRestorable = false; w.delegate = self
        w.center(); w.setFrameAutosaveName(name)
        return w
    }
    private func present(_ w: NSWindow?) {
        model.windowVisible = true
        NSApp.setActivationPolicy(.regular)
        w?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }
    /// Closing the last window leaves the app in the menu bar. Without a menu bar item, the app quits.
    func windowWillClose(_ notification: Notification) {
        let closing = notification.object as? NSWindow
        guard ![window, settings].contains(where: { $0 != nil && $0 !== closing && ($0!.isVisible || $0!.isMiniaturized) }) else { return }
        model.windowVisible = false
        if model.showsMenuBarIcon { NSApp.setActivationPolicy(.accessory) } else { NSApp.terminate(nil) }
    }

    // MARK: Menu bar item

    private func showMenuBarItem(_ show: Bool) {
        if !show { item.map(NSStatusBar.system.removeStatusItem); item = nil; return }
        guard item == nil else { return }
        let new = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength), menu = NSMenu()
        menu.delegate = self; new.menu = menu; item = new
        updateMenuBarItem()
    }
    private func updateMenuBarItem() {
        let label = "Headless Mic: " + model.look.title
        item?.button?.image = NSImage(systemSymbolName: model.menuBarSymbol, accessibilityDescription: label)
        item?.button?.toolTip = label
    }
    func menuNeedsUpdate(_ menu: NSMenu) {
        model.refresh(); menu.removeAllItems()
        let state = NSMenuItem(title: model.look.title, action: nil, keyEquivalent: ""); state.isEnabled = false
        menu.addItem(state)
        let toggle = add(menu, t("switch"), #selector(toggle))
        toggle.state = model.isOn ? .on : .off
        if model.busy || model.mustBeMoved { toggle.action = nil }
        menu.addItem(.separator())
        add(menu, t("menu.open"), #selector(showWindow))
        add(menu, t("open.sound"), #selector(openSound))
        add(menu, t("settings.menu"), #selector(showSettings), ",")
        if let version = model.newVersion { add(menu, String(format: t("updates.get"), version), #selector(openDownload)) }
        else { add(menu, t("updates.menu"), #selector(checkForUpdates)) }
        menu.addItem(.separator())
        add(menu, t("quit"), #selector(NSApplication.terminate(_:)), "q", target: NSApp)
    }
    @discardableResult private func add(_ menu: NSMenu, _ title: String, _ action: Selector, _ key: String = "", target: AnyObject? = nil) -> NSMenuItem {
        let i = NSMenuItem(title: title, action: action, keyEquivalent: key); i.target = target ?? self; menu.addItem(i); return i
    }

    // MARK: Main menu

    private func mainMenu() -> NSMenu {
        let bar = NSMenu()
        func sub(_ title: String) -> NSMenu { let i = NSMenuItem(), m = NSMenu(title: title); i.submenu = m; bar.addItem(i); return m }
        let app = sub("Headless Mic")
        add(app, t("about.menu"), #selector(about))
        add(app, t("updates.menu"), #selector(checkForUpdates))
        app.addItem(.separator())
        add(app, t("settings.menu"), #selector(showSettings), ",")
        app.addItem(.separator())
        add(app, t("hide"), #selector(NSApplication.hide(_:)), "h", target: NSApp)
        add(app, t("hide.others"), #selector(NSApplication.hideOtherApplications(_:)), "h", target: NSApp).keyEquivalentModifierMask = [.command, .option]
        add(app, t("show.all"), #selector(NSApplication.unhideAllApplications(_:)), target: NSApp)
        app.addItem(.separator())
        add(app, t("quit"), #selector(NSApplication.terminate(_:)), "q", target: NSApp)
        let windows = sub(t("window"))
        windows.addItem(NSMenuItem(title: t("minimize"), action: #selector(NSWindow.performMiniaturize(_:)), keyEquivalent: "m"))
        windows.addItem(NSMenuItem(title: t("close"), action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w"))
        NSApp.windowsMenu = windows
        let help = sub(t("help"))
        add(help, "Headless Mic " + t("help"), #selector(openHelp), "?")
        add(help, t("report"), #selector(openIssues))
        add(help, t("licenses"), #selector(openLicenses))
        NSApp.helpMenu = help
        return bar
    }

    @objc private func toggle() { model.turn(!model.isOn) }
    @objc private func about() { NSApp.activate(ignoringOtherApps: true); showAbout() }
    @objc private func checkForUpdates() { Task { await Updates.check(model, quiet: false) } }
    @objc private func openDownload() { open(repository + "/releases/latest") }
    @objc private func openSound() { open("x-apple.systempreferences:com.apple.Sound-Settings.extension?input") }
    @objc private func openHelp() { open(repository + "#faq") }
    @objc private func openIssues() { open(repository + "/issues") }
    @objc private func openLicenses() { if let url = Bundle.main.url(forResource: "Licenses", withExtension: "txt") { NSWorkspace.shared.open(url) } }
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
