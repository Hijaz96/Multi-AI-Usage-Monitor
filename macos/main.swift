import AppKit
import SwiftUI
import Charts
import Combine
import WidgetKit

struct WindowUsage: Decodable {
    let usedPercent: Double
    let resetsAt: Double?
    var left: Double { min(100, max(0, 100 - usedPercent)) }
}

struct Limits: Decodable {
    let resets: Int?
    let five, weekly: WindowUsage?
    let message: String
}

struct Day: Decodable {
    let date: String
    let total_tokens: Int
}

struct Report: Decodable {
    let available: Bool
    let days: [Day]
}

func read<T: Decodable>(_ script: String, _ args: [String] = []) -> T? {
    let task = Process()
    let pipe = Pipe()
    let python = ["/opt/homebrew/bin/python3", "/usr/local/bin/python3", "/usr/bin/python3"]
        .first(where: FileManager.default.isExecutableFile(atPath:))
    guard let python else { return nil }
    task.executableURL = URL(fileURLWithPath: python)
    task.arguments = ["-B", Bundle.main.resourceURL!.appendingPathComponent(script).path] + args
    task.standardOutput = pipe
    do {
        try task.run()
        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        task.waitUntilExit()
        return try JSONDecoder().decode(T.self, from: data)
    } catch { return nil }
}

class Monitor: ObservableObject {
    @Published var preferences = Preferences.load()
    @Published var limits: Limits?
    @Published var report: Report?
    @Published var updated: Date?
    @Published var busy = false

    func refresh() {
        guard !busy else { return }
        busy = true
        DispatchQueue.global(qos: .utility).async {
            let report: Report? = read("token-report-v3.py")
            DispatchQueue.main.async { self.report = report }
            let limits: Limits? = read("reader.py")
            DispatchQueue.main.async {
                self.limits = limits
                self.updated = Date()
                self.busy = false
            }
        }
    }
}

struct DragHandle: NSViewRepresentable {
    final class Handle: NSView {
        override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
        override func mouseDown(with event: NSEvent) {
            window?.performDrag(with: event)
        }
        override func resetCursorRects() {
            addCursorRect(bounds, cursor: .openHand)
        }
    }
    func makeNSView(context: Context) -> Handle { Handle() }
    func updateNSView(_ view: Handle, context: Context) {}
}

struct Dashboard: View {
    let reset: () -> Void
    let settings: () -> Void
    let minimize: () -> Void
    @ObservedObject var monitor: Monitor
    @AppStorage("period") var period = 7

    func meter(_ title: String, _ usage: WindowUsage?, _ color: Color) -> some View {
        Meter(title: title, value: usage.map { Int($0.left.rounded()) }, color: color,
              style: monitor.preferences.style, reset: usage?.resetsAt).frame(height: 32)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                HStack(spacing: 6) {
                    Image(systemName: "line.3.horizontal").foregroundStyle(.mint)
                    Text("Codex").font(.title2.bold())
                    Text("Remaining").foregroundStyle(.secondary)
                    Spacer()
                }
                .frame(height: 28)
                .overlay(DragHandle().help("Drag to move"))
                Button(action: settings) { Image(systemName: "gearshape") }.help("Settings")
                Button(action: minimize) {
                    Image(systemName: "minus").foregroundStyle(.yellow)
                }.help("Minimize to menu bar")
                Button { monitor.refresh() } label: {
                    Image(systemName: "arrow.clockwise")
                }.disabled(monitor.busy).help("Refresh usage")
            }
            meter("5 hours", monitor.limits?.five, monitor.preferences.color)
            meter("Weekly", monitor.limits?.weekly, monitor.preferences.secondary)
            Divider()
            let days = Array((monitor.report?.days ?? []).suffix(period))
            HStack {
                VStack(alignment: .leading) {
                    Text("Local tokens").foregroundStyle(.secondary)
                    Text(monitor.report?.available == true ?
                         days.reduce(0) { $0 + $1.total_tokens }.formatted() : "—")
                        .font(.title.bold().monospacedDigit())
                }
                Spacer()
                Picker("History", selection: $period) {
                    Text("7 days").tag(7)
                    Text("30 days").tag(30)
                }.labelsHidden().pickerStyle(.segmented).frame(width: 138)
            }
            if monitor.report?.available == true {
                Chart(days, id: \.date) { day in
                    BarMark(x: .value("Day", day.date), y: .value("Tokens", day.total_tokens))
                        .foregroundStyle(day.date == days.last?.date ? monitor.preferences.color : monitor.preferences.secondary.opacity(0.65))
                        .cornerRadius(3)
                }.chartXAxis(.hidden).chartYAxis(.hidden).frame(height: 56)
                HStack {
                    Text(String(days.first?.date.dropFirst(5) ?? ""))
                    Spacer()
                    Text("Today  \((days.last?.total_tokens ?? 0).formatted())")
                }.font(.caption)
            } else {
                Text(monitor.report == nil && monitor.busy ? "Reading sessions…" : "No local token history")
                    .frame(height: 56)
            }
            if monitor.busy {
                Text("Refreshing…")
            } else if monitor.limits?.five == nil && monitor.limits?.weekly == nil {
                Text(monitor.limits?.message ?? "Check Python and Codex installation")
                    .lineLimit(2).foregroundStyle(.orange)
            } else if let date = monitor.updated {
                HStack {
                    Text("Updated " + date.formatted(date: .omitted, time: .shortened))
                    Spacer()
                    Button("Reset… (\(monitor.limits?.resets.map(String.init) ?? "—"))", action: reset)
                }
                    .foregroundStyle(.secondary)
            }
        }
        .padding(20).frame(width: 350, height: 360)
        .background(LinearGradient(colors: [Color(red: 0.09, green: 0.17, blue: 0.21),
                                           Color(red: 0.07, green: 0.08, blue: 0.12)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .environment(\.colorScheme, .dark)
    }
}

class Delegate: NSObject, NSApplicationDelegate {
    let monitor = Monitor()
    let placement = Placement()
    let tile = NSPanel(contentRect: NSMakeRect(0, 0, 310, 168),
                       styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    let panel = NSPanel(contentRect: NSMakeRect(0, 0, 350, 360),
                        styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
    private var subscription: AnyCancellable?
    let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

    func applicationDidFinishLaunching(_ notification: Notification) {
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hidesOnDeactivate = false
        panel.isMovable = true
        panel.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        panel.contentView = NSHostingView(rootView: Dashboard(reset: { [weak self] in self?.reset() }, settings: { [weak self] in self?.settings() }, minimize: { [weak self] in self?.panel.orderOut(nil) }, monitor: monitor))
        panel.center()
        panel.setFrameAutosaveName("UsagePanel")
        // Keep the dashboard on demand when the desktop widget is in use.
        item.button?.image = NSImage(systemSymbolName: "chart.bar.fill", accessibilityDescription: "AI Usage")
        item.button?.imagePosition = .imageLeading
        let menu = NSMenu()
        let summary = menu.addItem(withTitle: "", action: nil, keyEquivalent: "")
        let credits = menu.addItem(withTitle: "Reset quota…", action: #selector(reset), keyEquivalent: "")
        credits.target = self
        menu.addItem(.separator())
        subscription = monitor.$limits.sink { [weak self] limits in
            if let limits, let plugins = Bundle.main.builtInPlugInsURL, FileManager.default.fileExists(atPath: plugins.appendingPathComponent("CodexQuota.appex").path) {
                let usage = Usage(date: Date(), five: limits.five.map { Int($0.left.rounded()) },
                                  weekly: limits.weekly.map { Int($0.left.rounded()) }, resets: limits.resets, preferences: self?.monitor.preferences,
                                  shortReset: limits.five?.resetsAt, weekReset: limits.weekly?.resetsAt)
                do {
                    try FileManager.default.createDirectory(at: Usage.file.deletingLastPathComponent(),
                        withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700])
                    try JSONEncoder().encode(usage).write(to: Usage.file, options: .atomic)
                    WidgetCenter.shared.reloadTimelines(ofKind: "CodexQuota")
                } catch { NSLog("Unable to update Codex widget snapshot") }
            }
            DispatchQueue.main.async {
                if let self, self.pendingReset && !self.monitor.busy {
                    self.pendingReset = false
                    self.reset()
                }
            }
            func percent(_ window: WindowUsage?) -> String {
                window.map { "\(Int($0.left.rounded()))%" } ?? "—"
            }
            let short = percent(limits?.five)
            let week = percent(limits?.weekly)
            let count = limits?.resets.map(String.init) ?? "—"
            summary.title = "Remaining   5 hours \(short) · Weekly \(week)"
            credits.title = "Reset quota…   Credits available  \(count)"
            self?.item.button?.title = " 5h \(short) · W \(week) · ↻ \(count)"
            self?.item.button?.toolTip = summary.title + "\n" + credits.title
        }
        #if !NATIVE_WIDGET
        setupDesktop(menu)
        #endif
        for (title, action) in [("Show / Hide Dashboard", #selector(toggle)),
                                ("Account & Settings…", #selector(settings)), ("Refresh", #selector(refresh)), ("Keep Dashboard on Top", #selector(pin(_:))),
                                ("Quit Monitor", #selector(quit))] {
            menu.addItem(withTitle: title, action: action, keyEquivalent: "").target = self
        }
        item.menu = menu
        refresh()
        schedule()
    }
    private var timer: Timer?
    private lazy var account = AccountModel { [weak self] in self?.refresh() }
    private var settingsWindow: NSWindow?
    private func schedule() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: Double(monitor.preferences.minutes * 60),
                                     repeats: true) { _ in self.refresh() }
    }

    @objc func settings() {
        NSApp.activate(ignoringOtherApps: true)
        if let window = settingsWindow, window.isVisible {
            window.makeKeyAndOrderFront(nil)
            return
        }
        account.run("status")
        let page = SettingsPage(account: account, editor: PreferencesEditor(monitor.preferences), save: { [weak self] value in
            guard let self else { return }
            UserDefaults.standard.set(try? JSONEncoder().encode(value), forKey: "preferences")
            self.monitor.preferences = value
            self.schedule()
            self.refresh()
            self.settingsWindow?.close()
        }, cancel: { [weak self] in self?.settingsWindow?.close() })
        let window = NSWindow(contentViewController: NSHostingController(rootView: page))
        window.styleMask = [.titled, .closable]
        window.isReleasedWhenClosed = false
        window.title = "Usage Monitor Settings"
        window.level = .floating
        window.center()
        settingsWindow = window
        window.makeKeyAndOrderFront(nil)
    }
    private var prompting = false
    private var pendingReset = false

    func application(_ application: NSApplication, open urls: [URL]) {
        if urls.contains(Usage.settingsURL) { settings(); return }
        if urls.contains(Usage.resetURL) {
            if monitor.busy || monitor.updated == nil { pendingReset = true }
            else { reset() }
        } else { panel.orderFrontRegardless() }
    }

    @objc func reset() {
        guard !prompting else { return }
        prompting = true
        defer { prompting = false }
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        guard !monitor.busy, let count = monitor.limits?.resets, count > 0 else {
            alert.messageText = monitor.busy ? "Refresh in progress" :
                (monitor.limits?.resets == 0 ? "No reset credits available" : "Refresh to check reset credits")
            alert.runModal()
            return
        }
        alert.messageText = "Use one Codex reset credit?"
        alert.informativeText = "Available credits: \(count). This will request a quota reset for the current Codex account. A spent credit cannot be recovered."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Cancel").keyEquivalent = "\r"
        alert.addButton(withTitle: "Use 1 Credit").hasDestructiveAction = true
        guard alert.runModal() == .alertSecondButtonReturn else { return }
        monitor.busy = true
        DispatchQueue.global(qos: .utility).async {
            struct Result: Decodable { let message: String }
            let result: Result? = read("codex-reset-credit", ["--confirm"])
            DispatchQueue.main.async {
                self.monitor.busy = false
                self.refresh()
                let notice = NSAlert()
                notice.messageText = "Codex reset"
                notice.informativeText = result?.message ?? "Result unknown. Check your account before trying again."
                notice.runModal()
            }
        }
    }

    @objc func toggle() {
        if panel.isVisible && panel.occlusionState.contains(.visible) { panel.orderOut(nil) }
        else { panel.orderFrontRegardless() }
    }
    @objc func pin(_ sender: NSMenuItem) {
        panel.level = panel.level == .floating ? .normal : .floating
        sender.state = panel.level == .floating ? .on : .off
        panel.orderFrontRegardless()
    }
    @objc func refresh() { monitor.refresh() }
    @objc func quit() { NSApp.terminate(nil) }
}

let app = NSApplication.shared
let delegate = Delegate()
app.delegate = delegate
app.run()
