import SwiftUI
import SwiftData

struct NewEventSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var courses: [Course]

    var defaultDate: Date

    @State private var title = ""
    @State private var start: Date
    @State private var end: Date
    @State private var type: CalendarEventType = .classSession
    @State private var repeatsWeekly = false
    @State private var selectedCourse: Course?

    init(defaultDate: Date) {
        self.defaultDate = defaultDate
        _start = State(initialValue: defaultDate)
        _end = State(initialValue: defaultDate.addingTimeInterval(3600))
    }

    var body: some View {
        NavigationStack {
            Form {
                TextField("Title", text: $title)
                Picker("Type", selection: $type) {
                    ForEach(CalendarEventType.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                DatePicker("Start", selection: $start)
                DatePicker("End", selection: $end)
                Toggle("Repeats weekly", isOn: $repeatsWeekly)

                Picker("Course", selection: $selectedCourse) {
                    Text("None").tag(Course?.none)
                    ForEach(courses) { course in
                        Text(course.emoji + " " + course.name).tag(Course?.some(course))
                    }
                }
            }
            .navigationTitle("New Event")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let event = CalendarEvent(title: title, startDate: start, endDate: end, type: type)
                        event.repeatsWeekly = repeatsWeekly
                        event.course = selectedCourse
                        context.insert(event)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
