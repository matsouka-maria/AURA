import SwiftUI
import SwiftData

enum CalendarViewMode: String, CaseIterable {
    case day = "Day", week = "Week", month = "Month"
}

struct CalendarView: View {
    @Query(sort: \CalendarEvent.startDate) private var events: [CalendarEvent]
    @Environment(\.modelContext) private var context

    @State private var mode: CalendarViewMode = .week
    @State private var selectedDate = Date()
    @State private var showingNewEvent = false

    var eventsForSelection: [CalendarEvent] {
        let cal = Foundation.Calendar.current
        switch mode {
        case .day:
            return events.filter { cal.isDate($0.startDate, inSameDayAs: selectedDate) }
        case .week:
            guard let interval = cal.dateInterval(of: .weekOfYear, for: selectedDate) else { return [] }
            return events.filter { interval.contains($0.startDate) }
        case .month:
            guard let interval = cal.dateInterval(of: .month, for: selectedDate) else { return [] }
            return events.filter { interval.contains($0.startDate) }
        }
    }

    var body: some View {
        NavigationStack {
            HStack(spacing: 0) {
                VStack {
                    Picker("View", selection: $mode) {
                        ForEach(CalendarViewMode.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .padding([.horizontal, .top])

                    DatePicker("", selection: $selectedDate, displayedComponents: .date)
                        .datePickerStyle(.graphical)
                        .labelsHidden()
                        .scaleEffect(1.35)
                        .padding(.vertical, 40)
                        .frame(maxWidth: .infinity)
                }
                .frame(minWidth: 420)

                Divider()

                List {
                    Section("Events") {
                        ForEach(eventsForSelection) { event in
                            HStack {
                                Circle()
                                    .fill(colorFor(event.type))
                                    .frame(width: 10, height: 10)
                                VStack(alignment: .leading) {
                                    Text(event.title).font(.subheadline)
                                    Text(event.startDate, style: .time)
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                if let course = event.course {
                                    Text(course.emoji)
                                }
                            }
                        }
                    }
                }
                .frame(minWidth: 300)
            }
            .navigationTitle("Calendar")
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 70) }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button { showingNewEvent = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showingNewEvent) {
                NewEventSheet(defaultDate: selectedDate)
            }
        }
    }

    private func colorFor(_ type: CalendarEventType) -> Color {
        switch type {
        case .classSession: return AuraPalette.lightBlue
        case .deadline: return AuraPalette.lightOrange
        case .exam: return AuraPalette.lightPink
        case .other: return AuraPalette.lightPurple
        }
    }
}
