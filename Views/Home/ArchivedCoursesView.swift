import SwiftUI
import SwiftData

struct ArchivedCoursesView: View {
    @Query(filter: #Predicate<Course> { $0.isArchived }) private var archivedCourses: [Course]
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                if archivedCourses.isEmpty {
                    Text("No archived courses")
                        .foregroundStyle(.tertiary)
                }
                ForEach(archivedCourses) { course in
                    HStack {
                        Text(course.emoji)
                        Text(course.name)
                        Spacer()
                        Button("Unarchive") {
                            withAnimation { course.isArchived = false }
                        }
                        .font(.caption.weight(.medium))
                    }
                }
                .onDelete { indices in
                    for index in indices {
                        context.delete(archivedCourses[index])
                    }
                }
            }
            .navigationTitle("Archived Courses")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
        }
    }
}
