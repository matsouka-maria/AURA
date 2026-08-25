import SwiftUI
import SwiftData

struct CoursePageView: View {
    @Bindable var course: Course
    @State private var selectedDB: CourseDatabaseType = .chapters
    @State private var showingIngestion = false
    @State private var showingNotes = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: AuraTheme.sectionSpacing) {
                BannerImagePicker(course: course)
                    .frame(height: 80)

                titleBlock

                StudyTimerBar(course: course)
                    .notionCard(padding: 16)

                databaseBlock

                canvasSection
            }
            .padding(32)
            .frame(maxWidth: 880)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(AuraTheme.canvasBackground)
        .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 70) }
        .navigationTitle(course.emoji + " " + course.name)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button { showingIngestion = true } label: {
                        Label("AI Ingest Materials", systemImage: "sparkles")
                    }
                    Button { showingNotes = true } label: {
                        Label("Course Notes", systemImage: "note.text")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
            }
        }
        .sheet(isPresented: $showingIngestion) {
            AIIngestionView(course: course)
        }
        .sheet(isPresented: $showingNotes) {
            CourseNotesView(course: course)
        }
    }

    // MARK: - Title block — quiet emoji badge, serif title, thin progress bar
    private var titleBlock: some View {
        HStack(alignment: .center, spacing: 18) {
            Text(course.emoji)
                .font(.system(size: 36))
                .frame(width: 64, height: 64)
                .background(Color(hex: course.accentColorHex).opacity(0.18), in: Circle())

            VStack(alignment: .leading, spacing: 6) {
                Text(course.name)
                    .font(AuraTheme.displayFont(26, weight: .medium))
                HStack(spacing: 6) {
                    Text("\(Int(course.completionPercentage * 100))% complete")
                    Text("·").foregroundStyle(.tertiary)
                    Text("\(course.items.count) items")
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
            }

            Spacer()
        }
    }

    // MARK: - Database block — quiet header, hairline card
    private var databaseBlock: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Text(selectedDB.rawValue.lowercased())
                    .font(.system(size: 15, weight: .medium, design: .serif))
                    .foregroundStyle(.secondary)
                Text("\(course.items(in: selectedDB).count)")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                Spacer()
            }

            Picker("Database", selection: $selectedDB) {
                ForEach(CourseDatabaseType.allCases) { db in
                    Text(db.rawValue).tag(db)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()

            DatabaseListView(course: course, databaseType: selectedDB)
                .padding(4)
                .id(selectedDB)
                .transition(.opacity.combined(with: .move(edge: .trailing)))
                .animation(.easeInOut(duration: 0.25), value: selectedDB)
        }
    }

    // MARK: - Notebooks & whiteboards
    private var canvasSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Text("notebooks & whiteboards")
                    .font(.system(size: 15, weight: .medium, design: .serif))
                    .foregroundStyle(.secondary)
                Spacer()
                NavigationLink {
                    CanvasListView(course: course)
                } label: {
                    Text("See all")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 14) {
                    ForEach(course.canvases.prefix(6)) { canvas in
                        NavigationLink(value: canvas) {
                            CanvasThumbnail(canvas: canvas, accentHex: course.accentColorHex)
                        }
                        .buttonStyle(.plain)
                        .hoverLift()
                    }

                    NavigationLink {
                        CanvasListView(course: course)
                    } label: {
                        VStack(spacing: 8) {
                            Image(systemName: "plus")
                                .font(.system(size: 16, weight: .light))
                                .foregroundStyle(.tertiary)
                            Text("New")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                        .frame(width: 116, height: 152)
                        .background(
                            RoundedRectangle(cornerRadius: AuraTheme.cornerRadius)
                                .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                                .foregroundStyle(.quaternary)
                        )
                    }
                    .buttonStyle(.plain)
                }
                .padding(.vertical, 2)
            }
        }
        .navigationDestination(for: Canvas.self) { canvas in
            CanvasEditorView(canvas: canvas)
        }
    }
}

struct CanvasThumbnail: View {
    let canvas: Canvas
    var accentHex: String = "#DED1D9"

    var body: some View {
        VStack(spacing: 8) {
            RoundedRectangle(cornerRadius: AuraTheme.cornerRadius)
                .fill(.background)
                .frame(width: 116, height: 152)
                .overlay(
                    RoundedRectangle(cornerRadius: AuraTheme.cornerRadius)
                        .stroke(AuraTheme.hairline, lineWidth: 1)
                )
                .overlay(
                    Image(systemName: canvas.type == .notebook ? "book.closed" : "square.on.square")
                        .font(.system(size: 20, weight: .light))
                        .foregroundStyle(.secondary)
                )
                .shadow(color: AuraTheme.cardShadow, radius: 6, y: 2)
            Text(canvas.title)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .frame(width: 116)
        }
    }
}
