import SwiftUI

struct SettingsPage: View {
    @ObservedObject var account: AccountModel
    @ObservedObject var editor: PreferencesEditor
    let save: (Preferences) -> Void
    let cancel: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            GroupBox {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Label("Codex account", systemImage: "person.crop.circle").bold()
                        Spacer()
                        Text(account.label).foregroundStyle(.secondary)
                    }
                    if let email = account.info?.email, !email.isEmpty {
                        Text(email).lineLimit(1).truncationMode(.middle).help(email)
                    }
                    if let error = account.error { Text(error).foregroundStyle(.orange) }
                    HStack {
                        Button("Refresh account") { account.run("status") }
                        Spacer()
                        if account.info?.status == "connected" {
                            Button("Sign out…") { account.confirmLogout() }
                        } else if account.info?.status == "disconnected" {
                            Button("Sign in with ChatGPT") { account.run("login") }
                        }
                    }.disabled(account.action != nil)
                }.padding(6)
            }
            Text("Claude and Custom API are coming soon.").foregroundStyle(.secondary)
            Picker("Refresh", selection: $editor.draft.minutes) {
                Text("1 minute").tag(1)
                Text("5 minutes").tag(5)
                Text("15 minutes").tag(15)
            }.pickerStyle(.segmented)
            Picker("Meters", selection: $editor.draft.style) {
                ForEach(["Numbers", "Bars", "Rings"], id: \.self) { Text($0) }
            }.pickerStyle(.segmented)
            Picker("Accent", selection: $editor.draft.accent) {
                ForEach(["Theme", "Cyan", "Green", "Amber"], id: \.self) { Text($0) }
            }.pickerStyle(.segmented)
            Meter(title: "Preview", value: 72, color: editor.draft.color, style: editor.draft.style)
                .frame(height: 32).padding().background(Color.black.opacity(0.8), in: RoundedRectangle(cornerRadius: 12))
                .environment(\.colorScheme, .dark)
            Text("The menu bar and dashboard refresh on this schedule. macOS controls desktop widget updates.")
                .font(.callout).foregroundStyle(.secondary).fixedSize(horizontal: false, vertical: true)
            HStack {
                Button("Restore Defaults") { editor.draft = Preferences() }
                Spacer()
                Button("Cancel", action: cancel).keyboardShortcut(.cancelAction)
                Button("Save") { save(editor.draft) }.keyboardShortcut(.defaultAction)
            }
        }.padding(24).frame(width: 430)
    }
}

class PreferencesEditor: ObservableObject {
    @Published var draft: Preferences
    init(_ value: Preferences) { draft = value }
}

struct AccountInfo: Decodable {
    let status: String
    let email, plan, message: String?
}

class AccountModel: ObservableObject {
    @Published var info: AccountInfo?
    @Published var action: String?
    @Published var error: String?
    let refresh: () -> Void
    init(refresh: @escaping () -> Void) { self.refresh = refresh }

    var label: String {
        switch action {
        case "login": return "Finish in your browser…"
        case "logout": return "Signing out…"
        case "status": return "Checking…"
        default: break
        }
        switch info?.status {
        case "connected":
            if let plan = info?.plan, !plan.isEmpty { return "Signed in · " + plan.capitalized }
            return "Signed in"
        case "disconnected": return "Signed out"
        default: return "Unavailable"
        }
    }

    func confirmLogout() {
        let alert = NSAlert()
        alert.messageText = "Sign out of Codex?"
        alert.informativeText = "This changes your shared Codex session immediately and may also sign you out of VS Code. Cancel in Settings won’t undo it."
        alert.addButton(withTitle: "Cancel")
        alert.addButton(withTitle: "Sign out").hasDestructiveAction = true
        if alert.runModal() == .alertSecondButtonReturn { run("logout") }
    }

    func run(_ mode: String) {
        guard action == nil else { return }
        action = mode
        error = nil
        DispatchQueue.global(qos: .utility).async {
            func request(_ command: String) -> AccountInfo? {
                read("codex-widget-account", [command])
            }
            let result = request(mode)
            let current = mode == "status" ? result : request("status")
            DispatchQueue.main.async {
                self.info = current
                self.action = nil
                if result == nil || result?.status == "error" {
                    self.error = result?.message ?? "Could not reach Codex."
                } else if current == nil || current?.status == "error" {
                    self.error = "Refresh to check your account."
                }
                if mode != "status" { self.refresh() }
            }
        }
    }
}
