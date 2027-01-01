import SwiftUI
import WidgetKit

// MARK: - Timeline Provider

struct AllowanceTimelineEntry: TimelineEntry {
    let date: Date
    let snapshot: HouseholdSnapshot
}

struct AllowanceTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> AllowanceTimelineEntry {
        AllowanceTimelineEntry(date: Date(), snapshot: .placeholder)
    }

    func getSnapshot(in context: Context, completion: @escaping (AllowanceTimelineEntry) -> Void) {
        completion(AllowanceTimelineEntry(date: Date(), snapshot: SnapshotStore.loadSnapshot()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<AllowanceTimelineEntry>) -> Void) {
        let snapshot = SnapshotStore.loadSnapshot()
        let entry = AllowanceTimelineEntry(date: Date(), snapshot: snapshot)
        let nextRefresh = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
        completion(Timeline(entries: [entry], policy: .after(nextRefresh)))
    }
}

// MARK: - Lock Screen & Home Screen Status Widget

struct AllowanceStatusWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: AllowanceTimelineEntry

    var body: some View {
        switch family {
        case .accessoryInline:
            inlineView
        case .accessoryRectangular:
            rectangularView
        case .accessoryCircular:
            circularView(entry.snapshot.luca)
        default:
            homeMediumView
        }
    }

    private var inlineView: some View {
        let n = entry.snapshot.waitingCount
        return Label(
            n == 0 ? "All caught up" : "\(n) waiting for review",
            systemImage: n == 0 ? "checkmark.circle" : "clock"
        )
    }

    private var rectangularView: some View {
        let s = entry.snapshot
        return VStack(alignment: .leading, spacing: 3) {
            kidLine(s.gaia, symbol: "sun.max.fill", showCredit: s.showCreditOnLockScreen)
            kidLine(s.luca, symbol: "moon.fill", showCredit: s.showCreditOnLockScreen)
            Text(s.waitingCount == 0 ? "All caught up" : "\(s.waitingCount) waiting · as of \(s.updatedAt.formatted(.dateTime.hour().minute()))")
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .containerBackground(.clear, for: .widget)
    }

    private func kidLine(_ kid: KidWidgetSummary, symbol: String, showCredit: Bool) -> some View {
        HStack(spacing: 4) {
            Image(systemName: symbol)
                .font(.caption2)
            Text(kid.name)
                .font(.caption.weight(.bold))
            Text(showCredit ? MoneyFormat.dollars(kid.credit) : "$—")
                .font(.caption.monospacedDigit())
            Spacer(minLength: 2)
            if kid.goalTitle != nil {
                Text("\(Int(kid.goalProgress * 100))%")
                    .font(.caption2.weight(.semibold).monospacedDigit())
            }
        }
        .lineLimit(1)
    }

    private func circularView(_ kid: KidWidgetSummary) -> some View {
        Gauge(value: kid.goalProgress) {
            Text(kid.id.initial)
                .font(.headline.weight(.bold))
        }
        .gaugeStyle(.accessoryCircularCapacity)
        .containerBackground(.clear, for: .widget)
    }

    private var homeMediumView: some View {
        let s = entry.snapshot
        return HStack(spacing: 12) {
            homeKidCard(s.gaia, bg: Color(red: 1.0, green: 0.91, blue: 0.88), accent: Color(red: 1.0, green: 0.47, blue: 0.31), ink: Color(red: 0.63, green: 0.16, blue: 0.06), symbol: "sun.max.fill")
            homeKidCard(s.luca, bg: Color(red: 0.88, green: 0.94, blue: 1.0), accent: Color(red: 0.28, green: 0.66, blue: 0.94), ink: Color(red: 0.06, green: 0.31, blue: 0.63), symbol: "moon.fill")
        }
        .containerBackground(Color(red: 0.98, green: 0.976, blue: 0.965), for: .widget)
    }

    private func homeKidCard(_ kid: KidWidgetSummary, bg: Color, accent: Color, ink: Color, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                    .foregroundStyle(accent)
                Text(kid.name)
                    .font(.headline.weight(.bold))
                    .foregroundStyle(ink)
            }
            Text(MoneyFormat.dollars(kid.credit))
                .font(.title2.weight(.bold).monospacedDigit())
                .foregroundStyle(Color(red: 0.145, green: 0.137, blue: 0.16))
            if let goal = kid.goalTitle {
                Text(goal)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                ProgressView(value: kid.goalProgress)
                    .tint(accent)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(bg, in: RoundedRectangle(cornerRadius: 14))
    }
}

struct AllowanceStatusWidget: Widget {
    let kind: String = "AllowanceStatusWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: AllowanceTimelineProvider()) { entry in
            AllowanceStatusWidgetView(entry: entry)
        }
        .configurationDisplayName("Heart Family Status")
        .description("Check Gaia and Luca's goal progress, music, and balance from the Lock Screen.")
        .supportedFamilies([.accessoryRectangular, .accessoryInline, .accessoryCircular, .systemMedium])
    }
}

@main
struct AllowanceWidgetBundle: WidgetBundle {
    var body: some Widget {
        AllowanceStatusWidget()
    }
}
