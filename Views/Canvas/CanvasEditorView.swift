import SwiftUI
import PencilKit
import SwiftData

struct CanvasEditorView: View {
    @Bindable var canvas: Canvas
    @Environment(\.modelContext) private var context

    @State private var currentDrawing: PKDrawing = PKDrawing()
    @State private var currentPage: Int = 0

    var body: some View {
        VStack(spacing: 0) {
            PencilCanvasRepresentable(drawing: $currentDrawing, isInfinite: canvas.type == .whiteboard)
                .onAppear { loadPage(currentPage) }
                .onChange(of: currentDrawing) { _, newValue in
                    saveCurrentPage(newValue)
                }

            if canvas.type == .notebook {
                pageBar
            }
        }
        .navigationTitle(canvas.title)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var pageBar: some View {
        HStack {
            Button {
                goToPage(currentPage - 1)
            } label: {
                Image(systemName: "chevron.left")
            }
            .disabled(currentPage == 0)

            Spacer()
            Text("Page \(currentPage + 1) of \(canvas.pageCount)")
                .font(.caption)
            Spacer()

            Button {
                goToPage(currentPage + 1)
            } label: {
                Image(systemName: "chevron.right")
            }

            Button {
                addPage()
            } label: {
                Image(systemName: "plus.square")
            }
        }
        .padding()
        .background(.thinMaterial)
    }

    private func loadPage(_ index: Int) {
        guard index < canvas.pageDrawingData.count,
              let drawing = try? PKDrawing(data: canvas.pageDrawingData[index]) else {
            currentDrawing = PKDrawing()
            return
        }
        currentDrawing = drawing
    }

    private func saveCurrentPage(_ drawing: PKDrawing) {
        while canvas.pageDrawingData.count <= currentPage {
            canvas.pageDrawingData.append(Data())
        }
        canvas.pageDrawingData[currentPage] = drawing.dataRepresentation()
        canvas.updatedAt = Date()
    }

    private func goToPage(_ index: Int) {
        guard index >= 0, index < canvas.pageCount else { return }
        currentPage = index
        loadPage(index)
    }

    private func addPage() {
        canvas.pageCount += 1
        canvas.pageDrawingData.append(Data())
        goToPage(canvas.pageCount - 1)
    }
}
