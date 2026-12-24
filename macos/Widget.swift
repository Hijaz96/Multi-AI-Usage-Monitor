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

@main
struct QuotaWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CodexQuota", provider: Provider()) { entry in
            let prefs = entry.preferences ?? Preferences()
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("Codex").font(.headline)
                    Spacer()
                    Link(destination: Usage.settingsURL) { Image(systemName: "gearshape").padding(4) }
                    Text(entry.date, style: .time).foregroundStyle(.secondary)
                }
                Meter(title: "5h left", value: entry.five, color: prefs.color, style: prefs.style)
                Meter(title: "Weekly left", value: entry.weekly, color: prefs.secondary, style: prefs.style)
                Link(destination: Usage.resetURL) {
                    Label("Reset… (\(entry.resets.map(String.init) ?? "—"))", systemImage: "arrow.clockwise")
                        .bold().frame(maxWidth: .infinity).padding(.vertical, 4)
                        .background(.primary.opacity(0.1), in: Capsule())
                }
            }.font(.caption).containerBackground(.background, for: .widget)
            .widgetURL(URL(string: "multiaiusage://show"))
        }
        .configurationDisplayName("Codex Usage")
        .description("Remaining quotas and reset credits. Open the monitor to confirm a reset.")
        .supportedFamilies([.systemMedium])
    }
}
