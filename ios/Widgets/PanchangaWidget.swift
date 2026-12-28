import WidgetKit
import SwiftUI
import SuryaSiddhantaCore

struct PanchangaTimelineEntry: TimelineEntry {
    let date: Date
    let snapshot: PanchangaSnapshot
}

struct PanchangaWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> PanchangaTimelineEntry {
        let snap = PanchangaCalculator.snapshot(date: Date(), location: LocationCatalog.ujjain, engine: .suryaSiddhanta)
        return PanchangaTimelineEntry(date: Date(), snapshot: snap)
    }

    func getSnapshot(in context: Context, completion: @escaping (PanchangaTimelineEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<PanchangaTimelineEntry>) -> Void) {
        let now = Date()
        let entries = (0..<6).map { offset -> PanchangaTimelineEntry in
            let d = now.addingTimeInterval(Double(offset) * 1800.0)
            let snap = PanchangaCalculator.snapshot(date: d, location: LocationCatalog.ujjain, engine: .suryaSiddhanta)
            return PanchangaTimelineEntry(date: d, snapshot: snap)
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct PanchangaWidgetView: View {
    let entry: PanchangaTimelineEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text("Sūrya Siddhānta")
                    .font(.caption2.bold())
                    .foregroundStyle(.orange)
                Spacer()
                Text(entry.snapshot.currentIstakala.compact)
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
            }
            Text(entry.snapshot.tithi.name)
                .font(.headline)
                .lineLimit(1)
            Text(entry.snapshot.nakshatra.name)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
            Spacer()
            Text("Ayanāṃśa \(DMSAngle(decimalDegrees: entry.snapshot.ayanamsaDegrees).formattedShort)")
                .font(.caption2.monospaced())
                .foregroundStyle(.secondary)
        }
        .padding(12)
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

@main
struct SuryaSiddhantaWidget: Widget {
    let kind: String = "SuryaSiddhantaWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: PanchangaWidgetProvider()) { entry in
            PanchangaWidgetView(entry: entry)
        }
        .configurationDisplayName("Sūrya Siddhānta Pañcāṅga")
        .description("Live Tithi, Nakṣatra, Ayanāṃśa, and Ghaṭī–Vighaṭī Iṣṭakāla.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
