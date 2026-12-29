import SwiftUI
import WidgetKit

struct DayEntry: TimelineEntry {
    let date: Date
}

struct DayProvider: TimelineProvider {
    func placeholder(in context: Context) -> DayEntry {
        DayEntry(date: .now)
    }

    func getSnapshot(in context: Context, completion: @escaping (DayEntry) -> Void) {
        completion(DayEntry(date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<DayEntry>) -> Void) {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)

        // The day number only changes at midnight, so one entry per day covers the week.
        let entries = (0..<7).map { offset in
            DayEntry(date: calendar.date(byAdding: .day, value: offset, to: today)!)
        }

        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct DayNumberView: View {
    @Environment(\.widgetFamily) private var family

    let date: Date

    var body: some View {
        Text(date, format: .dateTime.day())
            // Matches the text in Apple's own corner complications.
            .font(.system(size: 18, weight: .regular, design: .rounded))
            .foregroundStyle(.white.opacity(0.753))
            // widgetCurvesContent only curves text that has a visible label or gauge, so tilt it for the top-right corner here.
            .rotationEffect(.degrees(family == .accessoryCorner ? 30 : 0))
            .offset(family == .accessoryCorner ? CGSize(width: -4, height: -3) : .zero)
            .containerBackground(.clear, for: .widget)
    }
}

@main
struct DayNumberComplication: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "DayNumber", provider: DayProvider()) { entry in
            DayNumberView(date: entry.date)
        }
        .configurationDisplayName("Day Number")
        .description("The day of the month.")
        .supportedFamilies([.accessoryCorner, .accessoryCircular])
    }
}
