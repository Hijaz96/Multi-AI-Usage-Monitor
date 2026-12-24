import SwiftUI
import WidgetKit

extension Usage: TimelineEntry {}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> Usage {
        Usage(date: Date(), five: 65, weekly: 81, resets: 1)
    }
    func current() -> Usage {
        if let data = try? Data(contentsOf: Usage.file),
           let usage = try? JSONDecoder().decode(Usage.self, from: data) {
            return usage
        }
        return Usage(date: Date(), five: nil, weekly: nil, resets: nil)
    }
    func getSnapshot(in context: Context, completion: @escaping (Usage) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : current())
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<Usage>) -> Void) {
        completion(Timeline(entries: [current()], policy: .after(Date().addingTimeInterval(900))))
    }
}

struct QuotaView: View {
    @Environment(\.widgetFamily) var family
    let entry: Usage
    var body: some View {
        let prefs = entry.preferences ?? Preferences()
        let small = family == .systemSmall
        let large = family == .systemLarge
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("Codex").font(.headline)
                Spacer()
                if !small { Text(entry.date, style: .time).foregroundStyle(.secondary) }
                Link(destination: Usage.settingsURL) { Image(systemName: "gearshape").padding(3) }
            }
            Spacer(minLength: 0)
            Meter(title: small ? "5h" : "5h left", value: entry.five, color: prefs.color, style: prefs.style)
            Spacer(minLength: 0)
            Meter(title: small ? "Week" : "Weekly left", value: entry.weekly, color: prefs.secondary, style: prefs.style)
            Spacer(minLength: 0)
            if large {
                Divider()
                Text("Next resets").font(.headline)
                ForEach([0, 1], id: \.self) { index in
                    HStack {
                        Text(index == 0 ? "5 hours" : "Weekly")
                        Spacer()
                        if let time = index == 0 ? entry.shortReset : entry.weekReset {
                            Text(Date(timeIntervalSince1970: time).formatted(.dateTime.weekday().hour().minute()))
                        } else { Text("—") }
                    }.padding(.vertical, 5)
                }
                Spacer(minLength: 0)
            }
            HStack {
                if !small {
                    Link(destination: Usage.showURL) { Label("Dashboard", systemImage: "chart.bar.fill") }
                    Spacer()
                }
                Link(destination: Usage.resetURL) {
                    Text("Reset… (\(entry.resets.map(String.init) ?? "—"))").bold()
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(.primary.opacity(0.1), in: Capsule())
                }
            }
        }
        .font(small ? .caption : .callout)
        .containerBackground(.background, for: .widget)
        .widgetURL(Usage.showURL)
    }
}

struct QuotaWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CodexQuota", provider: Provider()) { entry in
            QuotaView(entry: entry)
        }
        .configurationDisplayName("Codex Usage")
        .description("Remaining quota and reset credits.")
        .supportedFamilies([.systemSmall, .systemMedium, .systemLarge])
    }
}

@main
struct MonitorWidgets: WidgetBundle {
    var body: some Widget { QuotaWidget() }
}
