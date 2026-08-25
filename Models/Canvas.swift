import SwiftData
import Foundation

/// A notebook or whiteboard, styled like GoodNotes. Unlimited per course.
@Model
final class Canvas {
    var id: UUID = UUID()
    var title: String
    var typeRaw: String = CanvasType.notebook.rawValue
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    /// Serialized PencilKit drawing data (PKDrawing.dataRepresentation), one per page.
    /// Infinite canvas whiteboards can use a single oversized page.
    var pageDrawingData: [Data] = []
    var pageCount: Int = 1

    var course: Course?

    var type: CanvasType {
        get { CanvasType(rawValue: typeRaw) ?? .notebook }
        set { typeRaw = newValue.rawValue }
    }

    init(title: String, type: CanvasType = .notebook) {
        self.title = title
        self.typeRaw = type.rawValue
    }
}
