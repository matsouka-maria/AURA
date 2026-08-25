import SwiftUI

struct CourseNotesView: View {
    @Bindable var course: Course
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Professor") {
                    TextField("Name", text: $course.professorName)
                    TextField("Email", text: $course.professorEmail)
                    TextField("Office Hours", text: $course.officeHours, axis: .vertical)
                }
                Section("Exam Prep") {
                    TextField("What to bring, rules, etc.", text: $course.examNotes, axis: .vertical)
                        .lineLimit(4...10)
                }
            }
            .navigationTitle("Course Notes")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
