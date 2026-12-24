import SwiftUI

final class DesktopFocus: ObservableObject {
    @Published private(set) var active = false
    private var observers: [NSObjectProtocol] = []
    private var timer: Timer?

    init() {
        let center = NSWorkspace.shared.notificationCenter
        for event in [NSWorkspace.didActivateApplicationNotification,
                      NSWorkspace.activeSpaceDidChangeNotification,
                      NSWorkspace.didWakeNotification] {
            observers.append(center.addObserver(forName: event, object: nil, queue: .main) { [weak self] _ in
                self?.update()
            })
        }
        update()
    }

    // Show Desktop can slide windows back into view without changing the
    // frontmost app. Ignore the narrow strips left along the screen edges.
    static func hasVisibleWindow(_ windows: [[String: Any]], on screens: [CGRect]) -> Bool {
        windows.contains { info in
            guard info[kCGWindowLayer as String] as? Int == 0,
                  (info[kCGWindowAlpha as String] as? Double ?? 1) > 0.05,
                  let bounds = info[kCGWindowBounds as String] as? NSDictionary,
                  let frame = CGRect(dictionaryRepresentation: bounds) else { return false }
            return screens.contains { screen in
                let visible = frame.intersection(screen)
                return visible.width >= 48 && visible.height >= 48
            }
        }
    }

    private func update() {
        guard NSWorkspace.shared.frontmostApplication?.bundleIdentifier == "com.apple.finder" else {
            timer?.invalidate()
            timer = nil
            if active { active = false }
            return
        }
        if timer == nil {
            let check = Timer(timeInterval: 0.20, repeats: true) { [weak self] _ in self?.update() }
            timer = check
            RunLoop.main.add(check, forMode: .common)
        }
        let height = NSScreen.screens.first?.frame.maxY ?? 0
        let screens = NSScreen.screens.map { screen in
            let rect = screen.visibleFrame
            return CGRect(x: rect.minX, y: height - rect.maxY, width: rect.width, height: rect.height)
        }
        guard let windows = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements],
                                                        kCGNullWindowID) as? [[String: Any]] else { return }
        let desktopVisible = !Self.hasVisibleWindow(windows, on: screens)
        if active != desktopVisible { active = desktopVisible }
    }

    deinit {
        timer?.invalidate()
        for observer in observers { NSWorkspace.shared.notificationCenter.removeObserver(observer) }
    }
}

struct DesktopTile: View {
    @ObservedObject var monitor: Monitor
    @ObservedObject var placement: Placement
    @StateObject private var focus = DesktopFocus()
    let dashboard: () -> Void
    let settings: () -> Void
    let reset: () -> Void

    var body: some View {
        let prefs = monitor.preferences
        let small = placement.format == .small
        let large = placement.format == .large
        VStack(spacing: small ? 5 : (large ? 7 : 9)) {
            HStack {
                HStack {
                    Image(systemName: "line.3.horizontal").foregroundStyle(prefs.color)
                    Text("Codex").font(.headline)
                    Spacer()
                    if !small, let date = monitor.updated {
                        Text(date, style: .time).font(.caption).foregroundStyle(.secondary)
                    }
                }.frame(height: 24).overlay(TileGrip(placement: placement).help("Drag to move"))
                Button { placement.editing.toggle() } label: {
                    Image(systemName: placement.editing ? "checkmark.circle.fill" : "pencil")
                        .foregroundStyle(prefs.color).padding(3)
                }.help(placement.editing ? "Done" : "Edit Widget")
                Button(action: settings) { Image(systemName: "gearshape").padding(4) }.help("Account & Settings")
            }
            Meter(title: "5h left", value: monitor.limits?.five.map { Int($0.left.rounded()) },
                  color: prefs.color, style: prefs.style)
            Meter(title: "Weekly left", value: monitor.limits?.weekly.map { Int($0.left.rounded()) },
                  color: prefs.secondary, style: prefs.style)
            if large {
                Divider()
                let days = Array((monitor.report?.days ?? []).suffix(7))
                HStack {
                    Text("Local tokens · 7 days")
                    Spacer()
                    Text(monitor.report?.available == true ? days.reduce(0) { $0 + $1.total_tokens }.formatted() : "—").bold()
                }
                let peak = max(1, days.map(\.total_tokens).max() ?? 1)
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(days, id: \.date) { day in
                        RoundedRectangle(cornerRadius: 4)
                            .fill(day.date == days.last?.date ? prefs.color : prefs.secondary.opacity(0.6))
                            .frame(height: max(2, 80 * CGFloat(day.total_tokens) / CGFloat(peak)))
                            .help(day.date + " · " + day.total_tokens.formatted())
                    }
                }.frame(height: 80)
                Text("Today  " + (days.last?.total_tokens.formatted() ?? "—")).font(.caption)
                Divider()
            }
            if placement.editing {
                HStack(spacing: 6) {
                    ForEach(TileSize.allCases, id: \.self) { choice in
                        Button { placement.resize(choice) } label: {
                            Text(small ? String(choice.rawValue.prefix(1)) : choice.rawValue)
                                .frame(maxWidth: .infinity).padding(.vertical, 4)
                                .background(prefs.color.opacity(choice == placement.format ? 0.42 : 0.1), in: Capsule())
                        }.help(choice.rawValue)
                    }
                    Image(systemName: "arrow.down.right.and.arrow.up.left")
                        .frame(width: 26, height: 26)
                        .overlay(TileGrip(placement: placement, resizing: true).help("Drag to resize"))
                }
            } else {
            HStack {
                Button(action: dashboard) {
                    if small { Image(systemName: "chart.bar.fill").help("Dashboard") }
                    else { Label("Dashboard", systemImage: "chart.bar.fill") }
                }
                Spacer()
                Button(action: reset) {
                    Text("Reset… (\(monitor.limits?.resets.map(String.init) ?? "—"))")
                        .padding(.horizontal, 10).padding(.vertical, 5)
                        .background(prefs.color.opacity(0.16), in: Capsule())
                }.disabled(monitor.busy)
            }.font(.callout)
            }
        }
        .font(small ? .caption : .body)
        .buttonStyle(.plain).padding(small ? 11 : 16).frame(maxWidth: .infinity, maxHeight: .infinity)
        .contextMenu {
            Button(placement.editing ? "Done" : "Edit Widget") { placement.editing.toggle() }
            ForEach(TileSize.allCases, id: \.self) { size in
                Button(size.rawValue) { placement.resize(size) }
            }
        }
        .background(LinearGradient(colors: [.white.opacity(0.045), .clear],
                                   startPoint: .topLeading, endPoint: .bottomTrailing))
        .background(Color(white: 0.12).opacity(0.94))
        .clipShape(RoundedRectangle(cornerRadius: 30))
        .overlay(RoundedRectangle(cornerRadius: 30).strokeBorder(placement.editing ? prefs.color : .white.opacity(0.13)))
        .environment(\.colorScheme, .dark)
        .saturation(focus.active || placement.editing ? 1 : 0)
        .animation(.easeInOut(duration: 0.22), value: focus.active)
    }
}

extension Delegate {
    func setupDesktop(_ menu: NSMenu) {
        tile.backgroundColor = .clear
        tile.isOpaque = false
        tile.hasShadow = false
        tile.hidesOnDeactivate = false
        tile.collectionBehavior = [.canJoinAllSpaces, .stationary, .ignoresCycle]
        tile.level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.desktopIconWindow)) + 1)
        let host = NSHostingView(rootView: DesktopTile(monitor: monitor, placement: placement,
            dashboard: { [weak self] in self?.panel.orderFrontRegardless() },
            settings: { [weak self] in self?.settings() },
            reset: { [weak self] in self?.reset() }))
        host.sizingOptions = []
        tile.contentView = host
        if let frame = NSScreen.main?.visibleFrame {
            tile.setFrameTopLeftPoint(NSPoint(x: frame.minX + 24, y: frame.maxY - 24))
        }
        if UserDefaults.standard.string(forKey: "desktopFrame") == nil {
            tile.setFrameUsingName("DesktopQuota")
        }
        placement.restore(tile)
        menu.addItem(withTitle: "Edit Widget…", action: #selector(editDesktop), keyEquivalent: "").target = self
        let control = menu.addItem(withTitle: "Desktop Widget", action: #selector(toggleDesktop(_:)), keyEquivalent: "")
        control.target = self
        if !UserDefaults.standard.bool(forKey: "hideDesktop") {
            tile.orderFrontRegardless()
            control.state = .on
        }
    }

    @objc func editDesktop() {
        if !tile.isVisible, let control = item.menu?.item(withTitle: "Desktop Widget") {
            toggleDesktop(control)
        }
        placement.editing = true
        tile.orderFrontRegardless()
    }

    @objc func toggleDesktop(_ sender: NSMenuItem) {
        let hide = tile.isVisible
        if hide { tile.orderOut(nil) } else { tile.orderFrontRegardless() }
        sender.state = hide ? .off : .on
        UserDefaults.standard.set(hide, forKey: "hideDesktop")
    }
}
