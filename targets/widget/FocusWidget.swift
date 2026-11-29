import SwiftUI
import WidgetKit

/// Active tasks in date order with readable dates. No calendar: order + date is what matters.
struct FocusWidget: Widget {
  var body: some WidgetConfiguration {
    StaticConfiguration(kind: "FocusWidget", provider: Provider()) { entry in
      FocusView(entry: entry)
        .containerBackground(Color.widgetBackground, for: .widget)
        .widgetURL(URL(string: "system2://focus"))
    }
    .configurationDisplayName("Focus")
    .description("Your scheduled tasks and open slots.")
    .supportedFamilies([.systemMedium])
  }
}

struct FocusView: View {
  let entry: Entry

  private var tasks: [Snapshot.Task] { entry.tasks }
  private var openText: String { entry.openSlots == 1 ? "1 slot open" : "\(entry.openSlots) slots open" }

  // A short timeline: slot meter, then each slot with its day.
  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack {
        SlotMeter(entry: entry, width: 96)
        Spacer()
        Text(entry.openSlots == 0 ? "All slots in use" : openText).font(.system(size: 13, weight: .semibold)).roundedNumbers().foregroundStyle(.secondary)
      }
      Spacer(minLength: 8)
      VStack(alignment: .leading, spacing: 14) {
        ForEach(0..<maxActive, id: \.self) { i in
          if i < tasks.count {
            // Overdue vs upcoming is told by color alone, so the day label stays short.
            timelineRow(dot: tasks[i].dot, title: tasks[i].title, when: Day.tiny(tasks[i].scheduledFor, today: entry.today),
                        whenColor: entry.isOverdue(tasks[i]) ? Color(UIColor.systemRed) : .primary)
          } else {
            timelineRow(dot: nil, title: "Open slot", when: "", whenColor: .secondary)
          }
        }
      }
      .background(alignment: .leading) {
        Rectangle().fill(.separator).frame(width: 1).padding(.vertical, 6).padding(.leading, 3.5)
      }
    }
  }

  private func timelineRow(dot: Color?, title: String, when: String, whenColor: Color) -> some View {
    HStack(spacing: 12) {
      Group {
        if let dot { Circle().fill(dot) } else { Circle().strokeBorder(.tertiary, style: StrokeStyle(lineWidth: 1.5, dash: [2, 2])) }
      }
      .frame(width: 8, height: 8)
      Text(title).font(.system(size: 15, weight: dot == nil ? .medium : .semibold)).lineLimit(1)
        .foregroundStyle(dot == nil ? .tertiary : .primary)
      Spacer(minLength: 6)
      Text(when).font(.system(size: 13, weight: .medium)).foregroundStyle(whenColor).lineLimit(1).fixedSize()
    }
  }
}
