import SwiftData
import Foundation

enum CalendarEventType: String, Codable, CaseIterable {
    case classSession = "Class"
    case deadline = "Deadline"
    case exam = "Exam"
    case other = "Other"
}

@Model
final class CalendarEvent {
    var id: UUID = UUID()
    var title: String
    var startDate: Date
    var endDate: Date
    var typeRaw: String = CalendarEventType.other.rawValue
    var isAllDay: Bool = false
    var repeatsWeekly: Bool = false // for recurring class sessions

    var course: Course?

    var type: CalendarEventType {
        get { CalendarEventType(rawValue: typeRaw) ?? .other }
        set { typeRaw = newValue.rawValue }
    }

    init(title: String, startDate: Date, endDate: Date, type: CalendarEventType = .other) {
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.typeRaw = type.rawValue
    }
}
