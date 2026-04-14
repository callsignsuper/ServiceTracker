import WidgetKit
import SwiftUI
import SwiftData

// MARK: - Entries

struct NextTaskEntry: TimelineEntry {
    let date: Date
    let title: String
    let subtitle: String
    let assetSymbol: String
    let assetColorName: String
    let overdue: Bool
}

struct RingsEntry: TimelineEntry {
    let date: Date
    let safe: Double
    let fresh: Double
    let shared: Double
    let overdueCount: Int
}

// MARK: - Providers

struct NextTaskProvider: TimelineProvider {
    func placeholder(in context: Context) -> NextTaskEntry {
        NextTaskEntry(
            date: Date(),
            title: "HVAC filter",
            subtitle: "Alex, today",
            assetSymbol: "house.fill",
            assetColorName: "green",
            overdue: false
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (NextTaskEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<NextTaskEntry>) -> Void) {
        let container = SharedModelContainer.create(cloudKit: false)
        let modelContext = ModelContext(container)

        let entry: NextTaskEntry
        if let data = WidgetDataService.nextTask(context: modelContext) {
            entry = NextTaskEntry(
                date: Date(),
                title: data.title,
                subtitle: data.subtitle,
                assetSymbol: data.assetSymbol,
                assetColorName: data.assetColorName,
                overdue: data.overdue
            )
        } else {
            entry = placeholder(in: context)
        }

        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

struct RingsProvider: TimelineProvider {
    func placeholder(in context: Context) -> RingsEntry {
        RingsEntry(date: Date(), safe: 0.85, fresh: 0.6, shared: 0.5, overdueCount: 1)
    }

    func getSnapshot(in context: Context, completion: @escaping (RingsEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<RingsEntry>) -> Void) {
        let container = SharedModelContainer.create(cloudKit: false)
        let modelContext = ModelContext(container)
        let data = WidgetDataService.ringState(context: modelContext)

        let entry = RingsEntry(
            date: Date(),
            safe: data.safe,
            fresh: data.fresh,
            shared: data.shared,
            overdueCount: data.overdueCount
        )

        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date()
        completion(Timeline(entries: [entry], policy: .after(nextUpdate)))
    }
}

// MARK: - Views

struct NextTaskWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    var entry: NextTaskEntry

    var body: some View {
        switch family {
        case .accessoryRectangular:
            HStack(spacing: 6) {
                Image(systemName: entry.assetSymbol)
                VStack(alignment: .leading, spacing: 0) {
                    Text(entry.title)
                        .font(.headline)
                        .lineLimit(1)
                    Text(entry.subtitle)
                        .font(.caption)
                        .lineLimit(1)
                }
            }
            .containerBackground(.fill.tertiary, for: .widget)
        default:
            VStack(alignment: .leading, spacing: 6) {
                Image(systemName: entry.assetSymbol)
                    .font(.title2)
                    .foregroundStyle(Color.named(entry.assetColorName))
                Text(entry.title)
                    .font(.headline)
                    .lineLimit(2)
                Text(entry.subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                Spacer()
            }
            .containerBackground(.fill.tertiary, for: .widget)
        }
    }
}

struct RingsWidgetEntryView: View {
    @Environment(\.widgetFamily) var family
    @Environment(\.showsWidgetContainerBackground) var showsBackground
    var entry: RingsEntry

    var body: some View {
        Group {
            switch family {
            case .systemMedium:
                HStack(spacing: 20) {
                    ThreeRingsView(
                        safe: entry.safe,
                        fresh: entry.fresh,
                        shared: entry.shared,
                        size: .large,
                        overdueCount: entry.overdueCount
                    )

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Household Health")
                            .font(.headline)
                            .lineLimit(1)

                        if entry.overdueCount > 0 {
                            HStack(spacing: 4) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .foregroundStyle(Color.healthRed)
                                Text("\(entry.overdueCount) overdue")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundStyle(Color.healthRed)
                            }
                        } else {
                            HStack(spacing: 4) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundStyle(Color.healthGreen)
                                Text("All caught up")
                                    .font(.subheadline)
                                    .fontWeight(.medium)
                                    .foregroundStyle(Color.healthGreen)
                            }
                        }

                        HStack(spacing: 12) {
                            ringLabel(color: .healthGreen, label: "Safe", value: entry.safe)
                            ringLabel(color: .blue, label: "Fresh", value: entry.fresh)
                            ringLabel(color: .orange, label: "Shared", value: entry.shared)
                        }
                    }
                }
                .containerBackground(.fill.tertiary, for: .widget)
            default:
                ThreeRingsView(
                    safe: entry.safe,
                    fresh: entry.fresh,
                    shared: entry.shared,
                    size: family == .systemSmall ? .medium : .large,
                    overdueCount: entry.overdueCount
                )
                .containerBackground(.fill.tertiary, for: .widget)
            }
        }
    }

    @ViewBuilder
    private func ringLabel(color: Color, label: String, value: Double) -> some View {
        VStack(spacing: 2) {
            Circle().fill(color).frame(width: 6, height: 6)
            Text("\(Int((value * 100).rounded()))%")
                .font(.caption2)
                .fontWeight(.medium)
                .monospacedDigit()
        }
    }
}

// MARK: - Widget definitions

struct NextTaskWidget: Widget {
    let kind: String = "NextTaskWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: NextTaskProvider()) { entry in
            NextTaskWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Next Task")
        .description("Your household's most urgent task at a glance.")
        .supportedFamilies([.accessoryRectangular, .systemSmall])
    }
}

struct HouseholdRingsWidget: Widget {
    let kind: String = "HouseholdRingsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: RingsProvider()) { entry in
            RingsWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Household Rings")
        .description("The three-ring household health indicator.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
