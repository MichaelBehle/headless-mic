// Looks up the latest release on GitHub. Nothing is downloaded or installed, the user decides.
import AppKit

@MainActor enum Updates {
    /// At most once a day. A new version only appears in the menu, never as a window.
    static func checkQuietly(_ model: Model) {
        let last = UserDefaults.standard.object(forKey: "lastUpdateCheck") as? Date ?? .distantPast
        guard Date().timeIntervalSince(last) > 86_400 else { return }
        UserDefaults.standard.set(Date(), forKey: "lastUpdateCheck")
        Task { await check(model, quiet: true) }
    }
    static func check(_ model: Model, quiet: Bool) async {
        struct Release: Decodable { let tag_name: String }
        let address = URL(string: "https://api.github.com/repos/MichaelBehle/headless-mic/releases/latest")!
        guard let (data, _) = try? await URLSession(configuration: .ephemeral).data(from: address),
              let release = try? JSONDecoder().decode(Release.self, from: data) else {
            if !quiet { show(t("updates.failed.title"), t("updates.failed.hint")) }
            return
        }
        let latest = release.tag_name.trimmingCharacters(in: CharacterSet(charactersIn: "v"))
        model.newVersion = isNewer(latest, than: appVersion) ? latest : nil
        if quiet { return }
        if model.newVersion != nil {
            if show(String(format: t("updates.new.title"), latest), t("updates.new.hint"), action: t("updates.download")) { open(repository + "/releases/latest") }
        } else { show(t("updates.none.title"), String(format: t("updates.none.hint"), appVersion)) }
    }
    nonisolated static func isNewer(_ a: String, than b: String) -> Bool { a.compare(b, options: .numeric) == .orderedDescending }

    @discardableResult private static func show(_ title: String, _ text: String, action: String? = nil) -> Bool {
        let alert = NSAlert(); alert.messageText = title; alert.informativeText = text
        if let action { alert.addButton(withTitle: action); alert.addButton(withTitle: t("later")) }
        NSApp.activate(ignoringOtherApps: true)
        return alert.runModal() == .alertFirstButtonReturn && action != nil
    }
}
