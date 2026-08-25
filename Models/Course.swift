import SwiftData
import Foundation

@Model
final class Course {
    var id: UUID = UUID()
    var name: String
    var emoji: String = "📘"
    var bannerImageData: Data?
    var accentColorHex: String = "#FFD1DC" // one of the fixed pastel palette
    var createdAt: Date = Date()
    var sortOrder: Int = 0
    var isArchived: Bool = false

    // Practical info notes
    var professorName: String = ""
    var professorEmail: String = ""
    var officeHours: String = ""
    var examNotes: String = "" // "what to bring to exams" etc.

    @Relationship(deleteRule: .cascade, inverse: \CourseItem.course)
    var items: [CourseItem] = []

    @Relationship(deleteRule: .cascade, inverse: \Canvas.course)
    var canvases: [Canvas] = []

    @Relationship(deleteRule: .cascade, inverse: \StudySession.course)
    var studySessions: [StudySession] = []

    init(name: String, emoji: String = "📘", accentColorHex: String = "#FFD1DC") {
        self.name = name
        self.emoji = emoji
        self.accentColorHex = accentColorHex
    }

    /// % completion used for the animated progress ring on the Home screen card
    var completionPercentage: Double {
        guard !items.isEmpty else { return 0 }
        let doneCount = items.filter { $0.status == .done }.count
        return Double(doneCount) / Double(items.count)
    }

    func items(in db: CourseDatabaseType) -> [CourseItem] {
        items.filter { $0.databaseType == db }
    }
}
