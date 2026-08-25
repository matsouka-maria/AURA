import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \Course.sortOrder) private var courses: [Course]

    @State private var showingNewCourse = false
    @State private var searchText = ""
    @State private var showingArchived = false

    var activeCourses: [Course] {
        courses.filter { !$0.isArchived }
    }

    var filteredCourses: [Course] {
        guard !searchText.trimmingCharacters(in: .whitespaces).isEmpty else { return activeCourses }
        return activeCourses.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    var body: some View {
        NavigationStack {
            GeometryReader { geo in
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        HomeBannerView()

                        HomeDashboardHeader()
                    }
                    .padding(.horizontal, 32)
                    .padding(.top, 28)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("your courses")
                            .font(AuraTheme.displayFont(34, weight: .regular))
                            .foregroundStyle(.primary)
                        Text("\(activeCourses.count) course\(activeCourses.count == 1 ? "" : "s")")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .tracking(0.3)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 32)
                    .padding(.top, 32)
                    .padding(.bottom, 16)

                    if activeCourses.count > 3 {
                        HStack(spacing: 8) {
                            Image(systemName: "magnifyingglass")
                                .font(.caption)
                                .foregroundStyle(.tertiary)
                            TextField("Search courses...", text: $searchText)
                                .textFieldStyle(.plain)
                                .font(.subheadline)
                            if !searchText.isEmpty {
                                Button {
                                    searchText = ""
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundStyle(.tertiary)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(10)
                        .background(.background, in: RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(AuraTheme.hairline, lineWidth: 1))
                        .padding(.horizontal, 32)
                        .padding(.bottom, 12)
                    }

                    if filteredCourses.isEmpty && searchText.isEmpty {
                        VStack(spacing: 14) {
                            Text("📖")
                                .font(.system(size: 44))
                            Text("nothing here yet")
                                .font(AuraTheme.displayFont(20, weight: .medium))
                            Text("add your first course to start organizing your studies")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .multilineTextAlignment(.center)
                            Button {
                                showingNewCourse = true
                            } label: {
                                Text("Add a Course")
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 20)
                                    .padding(.vertical, 10)
                                    .background(.primary.opacity(0.9), in: Capsule())
                                    .foregroundStyle(.background)
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 6)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 60)
                    } else if filteredCourses.isEmpty {
                        Text("No courses match \"\(searchText)\"")
                            .font(.subheadline)
                            .foregroundStyle(.tertiary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 60)
                    } else {
                        LazyVGrid(columns: adaptiveColumns(for: geo.size.width), spacing: 22) {
                            ForEach(filteredCourses) { course in
                                NavigationLink(value: course) {
                                    CourseCard(course: course)
                                }
                                .buttonStyle(.plain)
                                .hoverLift()
                                .transition(.scale(scale: 0.9).combined(with: .opacity))
                                .onDrag {
                                    draggedSortOrder = course.sortOrder
                                    return NSItemProvider(object: course.id.uuidString as NSString)
                                }
                                .onDrop(of: [.text], delegate: CourseDropDelegate(course: course, courses: filteredCourses, context: context))
                                .contextMenu {
                                    Button {
                                        withAnimation { course.isArchived = true }
                                    } label: {
                                        Label("Archive", systemImage: "archivebox")
                                    }
                                }
                            }

                            Button {
                                showingNewCourse = true
                            } label: {
                                VStack(spacing: 10) {
                                    Image(systemName: "plus")
                                        .font(.system(size: 20, weight: .light))
                                        .foregroundStyle(.tertiary)
                                    Text("New Course")
                                        .font(.subheadline.weight(.regular))
                                        .foregroundStyle(.tertiary)
                                }
                                .frame(maxWidth: .infinity, minHeight: 260)
                                .background(
                                    RoundedRectangle(cornerRadius: AuraTheme.cornerRadius)
                                        .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                                        .foregroundStyle(.quaternary)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 32)
                        .padding(.bottom, 12)
                        .animation(.spring(response: 0.4, dampingFraction: 0.8), value: activeCourses.count)
                    }

                    let archivedCount = courses.count - activeCourses.count
                    if archivedCount > 0 {
                        Button {
                            showingArchived = true
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "archivebox")
                                Text("\(archivedCount) archived course\(archivedCount == 1 ? "" : "s")")
                            }
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 32)
                        .padding(.bottom, 24)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AuraTheme.canvasBackground)
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 70) }
            .navigationDestination(for: Course.self) { course in
                CoursePageView(course: course)
            }
            .sheet(isPresented: $showingNewCourse) {
                NewCourseSheet()
            }
            .sheet(isPresented: $showingArchived) {
                ArchivedCoursesView()
            }
        }
    }

    private func adaptiveColumns(for width: CGFloat) -> [GridItem] {
        let totalItems = max(courses.count + 1, 1)
        let idealCardWidth: CGFloat = 260
        let maxColumns = max(1, Int(width / idealCardWidth))
        let columnCount = min(maxColumns, max(1, totalItems))
        return Array(repeating: GridItem(.flexible(), spacing: 22), count: columnCount)
    }
}

/// Enables drag-to-reorder on the course grid — swaps sortOrder when a drag crosses into a new card.
struct CourseDropDelegate: DropDelegate {
    let course: Course
    let courses: [Course]
    let context: ModelContext

    func performDrop(info: DropInfo) -> Bool { true }

    func dropEntered(info: DropInfo) {
        // Find which course is currently being dragged via its position in the array,
        // then swap sortOrder with the course being hovered over.
        guard let draggedIndex = courses.firstIndex(where: { $0.sortOrder == draggedSortOrder }),
              let targetIndex = courses.firstIndex(where: { $0.id == course.id }),
              draggedIndex != targetIndex else { return }

        let draggedCourse = courses[draggedIndex]
        withAnimation(.easeInOut(duration: 0.2)) {
            let temp = draggedCourse.sortOrder
            draggedCourse.sortOrder = course.sortOrder
            course.sortOrder = temp
        }
        draggedSortOrder = course.sortOrder
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        DropProposal(operation: .move)
    }
}

/// Tracks the sortOrder of the course currently being dragged, since NSItemProvider
/// round-trips through async text and isn't reliable mid-drag for direct object refs.
var draggedSortOrder: Int = -1

struct CourseCard: View {
    let course: Course

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                if let data = course.bannerImageData, let img = platformImage(data) {
                    img
                        .resizable()
                        .scaledToFill()
                        .frame(height: 150)
                        .clipped()
                } else {
                    Rectangle()
                        .fill(Color(hex: course.accentColorHex).opacity(0.35))
                        .frame(height: 150)
                        .overlay(
                            Text(course.emoji)
                                .font(.system(size: 46))
                        )
                }

                // small quiet accent dot, not a loud badge
                Circle()
                    .fill(Color(hex: course.accentColorHex))
                    .frame(width: 10, height: 10)
                    .padding(14)
            }
            .clipShape(
                .rect(topLeadingRadius: AuraTheme.cornerRadius, topTrailingRadius: AuraTheme.cornerRadius)
            )

            VStack(alignment: .leading, spacing: 10) {
                Text(course.name)
                    .font(.system(size: 17, weight: .medium, design: .serif))
                    .lineLimit(1)
                    .foregroundStyle(.primary)

                HStack(spacing: 8) {
                    ProgressView(value: course.completionPercentage)
                        .tint(Color(hex: course.accentColorHex))
                        .frame(maxWidth: .infinity)
                    Text("\(Int(course.completionPercentage * 100))%")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(.secondary)
                        .monospacedDigit()
                }
            }
            .padding(18)
        }
        .frame(minHeight: 250)
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius))
        .overlay(
            RoundedRectangle(cornerRadius: AuraTheme.cornerRadius)
                .stroke(AuraTheme.hairline, lineWidth: 1)
        )
        .shadow(color: AuraTheme.cardShadow, radius: 10, y: 4)
    }

    private func platformImage(_ data: Data) -> Image? {
        #if os(macOS)
        guard let img = NSImage(data: data) else { return nil }
        return Image(nsImage: img)
        #else
        guard let img = UIImage(data: data) else { return nil }
        return Image(uiImage: img)
        #endif
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
