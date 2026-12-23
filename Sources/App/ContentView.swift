// The main window: one switch and one line that says what is going on.
import SwiftUI
import ServiceManagement

struct ContentView: View {
    @ObservedObject var model: Model

    var body: some View {
        let look = model.look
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
            Text(model.showsMenuBarIcon ? t("close.menubar") : t("close.hint")).font(.caption).foregroundStyle(.secondary).padding(.top, 14)
        }
        .padding(24).frame(width: 420)
    }
}

struct SettingsView: View {
    @ObservedObject var model: Model
    var body: some View {
        Form {
            Toggle(t("settings.login"), isOn: Binding(get: { model.opensAtLogin }, set: { model.setOpensAtLogin($0) }))
            Toggle(t("settings.menubar"), isOn: $model.showsMenuBarIcon)
            Toggle(isOn: $model.checksForUpdates) {
                Text(t("settings.updates")); Text(t("settings.updates.hint"))
            }
        }
        .formStyle(.grouped).fixedSize(horizontal: false, vertical: true).frame(width: 420)
    }
}
