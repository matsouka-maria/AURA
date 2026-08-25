import SwiftData
import Foundation

/// A single entry inside one of a course's 4 databases: Chapters, Exercises, Textbooks, Problem Sets
@Model
final class CourseItem {
    var id: UUID = UUID()
    var title: String
    var databaseType: CourseDatabaseType
    var statusRaw: String = ItemStatus.notStarted.rawValue
    var notes: String = ""
    var dueDate: Date?
    var sourceFileName: String? // set when created via AI ingestion
    var imageData: Data? // optional attached picture (e.g. photo of handwritten work, textbook page)
    var createdAt: Date = Date()

    var course: Course?

    var status: ItemStatus {
        get { ItemStatus(rawValue: statusRaw) ?? .notStarted }
        set { statusRaw = newValue.rawValue }
    }

    init(title: String, databaseType: CourseDatabaseType, status: ItemStatus = .notStarted) {
        self.title = title
        self.databaseType = databaseType
        self.statusRaw = status.rawValue
    }
}
