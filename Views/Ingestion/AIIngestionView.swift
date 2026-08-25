import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct AIIngestionView: View {
    @Bindable var course: Course
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var showingFilePicker = false
    @State private var isProcessing = false
    @State private var statusMessage = ""
    @State private var pickedFiles: [URL] = []
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image(systemName: "sparkles")
                    .font(.system(size: 48))
                    .foregroundStyle(AuraPalette.lightPurple)

                Text("Upload e-Class Material")
                    .font(.title2).bold()
                Text("PDFs or ZIP files get automatically sorted into Chapters, Exercises, Textbooks, and Problem Sets.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                Button {
                    showingFilePicker = true
                } label: {
                    Label("Choose Files", systemImage: "doc.badge.plus")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AuraPalette.lightBlue, in: RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)

                if !pickedFiles.isEmpty {
                    List(pickedFiles, id: \.self) { url in
                        Text(url.lastPathComponent)
                    }
                    .frame(maxHeight: 200)
                }

                if isProcessing {
                    ProgressView(statusMessage)
                }

                Spacer()

                Button {
                    processFiles()
                } label: {
                    Text("Ingest & Organize")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AuraPalette.lightGreen, in: RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)
                .disabled(pickedFiles.isEmpty || isProcessing)
            }
            .padding(.top, 32)
            .navigationTitle("AI Ingestion")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .fileImporter(
                isPresented: $showingFilePicker,
                allowedContentTypes: [.pdf, .zip],
                allowsMultipleSelection: true
            ) { result in
                switch result {
                case .success(let urls):
                    pickedFiles = urls
                case .failure(let error):
                    errorMessage = "Couldn't read files: \(error.localizedDescription)"
                }
            }
            .alert("Ingestion Error", isPresented: .constant(errorMessage != nil), actions: {
                Button("OK") { errorMessage = nil }
            }, message: {
                Text(errorMessage ?? "")
            })
        }
    }

    /// Calls the ingestion pipeline (see AIIngestionService) which classifies each
    /// document into a CourseDatabaseType and creates CourseItems automatically.
    private func processFiles() {
        isProcessing = true
        statusMessage = "Reading files..."

        Task {
            do {
                let results = try await AIIngestionService.shared.ingest(fileURLs: pickedFiles)
                await MainActor.run {
                    statusMessage = "Sorting into databases..."
                    for result in results {
                        let item = CourseItem(title: result.suggestedTitle, databaseType: result.databaseType)
                        item.sourceFileName = result.originalFileName
                        item.course = course
                        context.insert(item)
                    }
                    isProcessing = false
                    dismiss()
                }
            } catch {
                await MainActor.run {
                    isProcessing = false
                    errorMessage = "AI ingestion failed: \(error.localizedDescription)\n\nCheck: your ANTHROPIC_API_KEY is set in the scheme, and App Sandbox has 'Outgoing Connections (Client)' + 'User Selected File - Read' enabled in Signing & Capabilities."
                }
            }
        }
    }
}
