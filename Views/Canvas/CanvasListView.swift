import SwiftUI
import SwiftData

struct CanvasListView: View {
    @Bindable var course: Course
    @Environment(\.modelContext) private var context
    @State private var showingNew = false
    @State private var newTitle = ""
    @State private var newType: CanvasType = .notebook

    let columns = [GridItem(.adaptive(minimum: 110), spacing: 12)]

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(course.canvases) { canvas in
                    NavigationLink(value: canvas) {
                        CanvasThumbnail(canvas: canvas)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
        }
        .navigationTitle("Notebooks & Whiteboards")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { showingNew = true } label: { Image(systemName: "plus") }
            }
        }
        .sheet(isPresented: $showingNew) {
            NavigationStack {
                Form {
                    TextField("Title", text: $newTitle)
                    Picker("Type", selection: $newType) {
                        Text("Notebook").tag(CanvasType.notebook)
                        Text("Whiteboard").tag(CanvasType.whiteboard)
                    }
                    .pickerStyle(.segmented)
                }
                .navigationTitle("New Canvas")
                .toolbar {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Create") {
                            let canvas = Canvas(title: newTitle.isEmpty ? "Untitled" : newTitle, type: newType)
                            canvas.course = course
                            context.insert(canvas)
                            newTitle = ""
                            showingNew = false
                        }
                    }
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showingNew = false }
                    }
                }
            }
        }
    }
}
