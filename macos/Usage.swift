import Foundation

struct Usage: Codable {
    let date: Date
    let five, weekly, resets: Int?
    var preferences: Preferences? = nil
    var shortReset: Double? = nil
    var weekReset: Double? = nil
    static let showURL = URL(string: "multiaiusage://show")!
    static let file = URL(fileURLWithPath: String(cString: getpwuid(getuid()).pointee.pw_dir))
        .appendingPathComponent(".local/state/multi-ai-monitor/usage.json")
    static let settingsURL = URL(string: "multiaiusage://settings")!
    static let resetURL = URL(string: "multiaiusage://reset")!
}

import SwiftUI

struct Preferences: Codable, Equatable {
    var minutes = 5
    var style = "Bars"
    var accent = "Theme"
    static func load() -> Preferences {
        guard let data = UserDefaults.standard.data(forKey: "preferences"),
              let value = try? JSONDecoder().decode(Self.self, from: data) else { return Self() }
        return value
    }
    var color: Color {
        switch accent {
        case "Cyan": return .cyan
        case "Green": return .green
        case "Amber": return .orange
        default: return .mint
        }
    }
    var secondary: Color { accent == "Theme" ? .cyan : color }
}

struct Meter: View {
    let title: String
    let value: Int?
    let color: Color
    let style: String
    var reset: Double? = nil
    var body: some View {
        let fraction = Double(value ?? 0) / 100
        VStack(spacing: 5) {
            HStack {
                Text(title).bold()
                Spacer()
                if let reset {
                    Text("Resets " + Date(timeIntervalSince1970: reset).formatted(
                        .dateTime.weekday().hour().minute())).foregroundStyle(.secondary)
                }
                if style == "Rings" {
                    ZStack {
                        Circle().stroke(color.opacity(0.2), lineWidth: 3)
                        Circle().trim(from: 0, to: fraction)
                            .stroke(color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                    }.frame(width: 21, height: 21)
                }
                Text(value.map { "\($0)%" } ?? "—")
                    .font(style == "Numbers" ? .title3.bold() : .headline)
                    .monospacedDigit().foregroundStyle(color)
            }
            if style == "Bars" {
                GeometryReader { geo in
                    Capsule().fill(color.opacity(0.18))
                        .overlay(alignment: .leading) {
                            Capsule().fill(color).frame(width: geo.size.width * fraction)
                        }
                }.frame(height: 5)
            }
        }
    }
}
