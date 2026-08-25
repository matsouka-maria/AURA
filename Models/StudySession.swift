import SwiftData
import Foundation

/// A logged block of study time, used to power the daily/weekly/yearly analytics dashboard.
@Model
final class StudySession {
    var id: UUID = UUID()
    var startDate: Date
    var durationSeconds: TimeInterval

    var course: Course?

    init(startDate: Date, durationSeconds: TimeInterval, course: Course?) {
        self.startDate = startDate
        self.durationSeconds = durationSeconds
        self.course = course
    }
}

/// User-defined daily/weekly study goal per course (or overall, if course is nil)
@Model
final class StudyGoal {
    var id: UUID = UUID()
    var targetSecondsPerDay: TimeInterval
    var notificationsEnabled: Bool = true
    var course: Course? // nil = overall goal across all courses

    init(targetSecondsPerDay: TimeInterval, course: Course? = nil) {
        self.targetSecondsPerDay = targetSecondsPerDay
        self.course = course
    }
}
