import SwiftData
import Foundation

/// Reminders-style task. Completed tasks move to a "Done" view instead of disappearing.
@Model
final class AuraTask {
    var id: UUID = UUID()
    var title: String
    var isCompleted: Bool = false
    var completedAt: Date?
    var dueDate: Date?
    var createdAt: Date = Date()

    var course: Course? // optional link to a course

    init(title: String, dueDate: Date? = nil, course: Course? = nil) {
        self.title = title
        self.dueDate = dueDate
        self.course = course
    }

    func markComplete() {
        isCompleted = true
        completedAt = Date()
    }

    func markIncomplete() {
        isCompleted = false
        completedAt = nil
    }
}
