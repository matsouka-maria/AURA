import SwiftUI
import SwiftData

struct NewCourseSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var existingCourses: [Course]

    @State private var name = ""
    @State private var emoji = "📘"
    @State private var selectedColorHex = "#FFD1DC"

    let paletteHex = ["#FFD1DC", "#DED1FA", "#CCE0FF", "#FFDEBA", "#D1F0D4"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Course") {
                    TextField("Course name", text: $name)
                    TextField("Emoji", text: $emoji)
                }
                Section("Card Color") {
                    HStack {
                        ForEach(paletteHex, id: \.self) { hex in
                            Circle()
                                .fill(Color(hex: hex))
                                .frame(width: 32, height: 32)
                                .overlay(
                                    Circle().stroke(.primary, lineWidth: selectedColorHex == hex ? 2 : 0)
                                )
                                .onTapGesture { selectedColorHex = hex }
                        }
                    }
                }
            }
            .navigationTitle("New Course")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        let course = Course(name: name, emoji: emoji, accentColorHex: selectedColorHex)
                        course.sortOrder = existingCourses.count
                        context.insert(course)
                        // Seed default Notes canvas is optional; leaving empty per-course by default
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
        }
    }
}
