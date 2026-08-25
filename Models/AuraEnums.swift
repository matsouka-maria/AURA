import SwiftUI

/// Status color coding used across Chapters, Exercises, Textbooks, Problem Sets, Tasks
enum ItemStatus: String, Codable, CaseIterable, Identifiable {
    case notStarted = "Not Started"
    case inProgress = "In Progress"
    case done = "Done"

    var id: String { rawValue }

    var color: Color {
        switch self {
        case .notStarted: return .gray
        case .inProgress: return AuraPalette.lightBlue
        case .done: return AuraPalette.lightPink
        }
    }
}

/// Fixed pastel palette — muted and quiet, not bright/candy pastel.
enum AuraPalette {
    static let lightPink = Color(red: 0.94, green: 0.83, blue: 0.85)
    static let lightPurple = Color(red: 0.85, green: 0.82, blue: 0.90)
    static let lightBlue = Color(red: 0.80, green: 0.86, blue: 0.91)
    static let lightOrange = Color(red: 0.93, green: 0.85, blue: 0.75)
    static let lightGreen = Color(red: 0.82, green: 0.88, blue: 0.82)

    static let all: [Color] = [lightPink, lightPurple, lightBlue, lightOrange, lightGreen]
}

/// Which built-in database a course item belongs to
enum CourseDatabaseType: String, Codable, CaseIterable, Identifiable {
    case chapters = "Chapters"
    case exercises = "Exercises"
    case textbooks = "Textbooks"
    case problemSets = "Problem Sets"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .chapters: return "book"
        case .exercises: return "pencil.and.list.clipboard"
        case .textbooks: return "books.vertical"
        case .problemSets: return "function"
        }
    }
}

enum CanvasType: String, Codable {
    case notebook = "Notebook"
    case whiteboard = "Whiteboard"
}

enum AppearanceMode: String, Codable, CaseIterable {
    case light, dark, system
}
