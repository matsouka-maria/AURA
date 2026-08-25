import SwiftUI
import SwiftData
import PhotosUI

struct DatabaseListView: View {
    @Bindable var course: Course
    let databaseType: CourseDatabaseType
    @Environment(\.modelContext) private var context
    @State private var newTitle = ""
    @State private var showingAdd = false

    var items: [CourseItem] {
        course.items(in: databaseType).sorted { $0.createdAt < $1.createdAt }
    }

    let columns = [GridItem(.adaptive(minimum: 168), spacing: 14)]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if items.isEmpty {
                Text("Nothing here yet")
                    .font(.subheadline)
                    .foregroundStyle(.tertiary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 30)
            } else {
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(items) { item in
                        CourseItemBlock(item: item)
                    }
                }
            }

            if showingAdd {
                HStack(spacing: 10) {
                    Image(systemName: "plus")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    TextField("Add \(databaseType.rawValue.dropLast(databaseType.rawValue.hasSuffix("s") ? 1 : 0))...", text: $newTitle)
                        .textFieldStyle(.plain)
                        .font(.subheadline)
                        .onSubmit { addItem() }
                    Button("Add") { addItem() }
                        .font(.caption.weight(.medium))
                        .disabled(newTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding(12)
                .background(.background, in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(AuraTheme.hairline, lineWidth: 1))
                .transition(.move(edge: .top).combined(with: .opacity))
            } else {
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { showingAdd = true }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "plus")
                        Text("Add \(databaseType.rawValue.dropLast(databaseType.rawValue.hasSuffix("s") ? 1 : 0))")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.tertiary)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func addItem() {
        let trimmed = newTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        let item = CourseItem(title: trimmed, databaseType: databaseType)
        item.course = course
        context.insert(item)
        newTitle = ""
    }
}

/// A rich visual block for a course item — image/status color strip on top,
/// title + due date + status pill below. This is what makes Chapters/Exercises
/// etc feel like a Notion gallery instead of a plain checklist.
struct CourseItemBlock: View {
    @Bindable var item: CourseItem
    @State private var photoItem: PhotosPickerItem?
    @State private var hovering = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                if let data = item.imageData, let img = platformImage(data) {
                    img
                        .resizable()
                        .scaledToFill()
                        .frame(height: 90)
                        .clipped()
                } else {
                    Rectangle()
                        .fill(item.status.color.opacity(0.35))
                        .frame(height: 90)
                        .overlay(
                            Image(systemName: iconFor(item.status))
                                .font(.system(size: 20, weight: .light))
                                .foregroundStyle(.white.opacity(0.85))
                        )
                }

                PhotosPicker(selection: $photoItem, matching: .images) {
                    Image(systemName: "camera.fill")
                        .font(.caption2)
                        .padding(6)
                        .background(.thinMaterial, in: Circle())
                }
                .buttonStyle(.plain)
                .padding(8)
                .opacity(hovering ? 1 : 0.7)
            }
            .clipShape(.rect(topLeadingRadius: 14, topTrailingRadius: 14))

            VStack(alignment: .leading, spacing: 8) {
                Text(item.title)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(2)
                    .strikethrough(item.status == .done)
                    .foregroundStyle(item.status == .done ? .secondary : .primary)

                HStack {
                    Menu {
                        ForEach(ItemStatus.allCases) { status in
                            Button(status.rawValue) {
                                withAnimation(.easeInOut(duration: 0.3)) { item.status = status }
                            }
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Circle()
                                .fill(item.status.color)
                                .frame(width: 7, height: 7)
                            Text(item.status.rawValue)
                                .font(.caption2)
                        }
                        .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    Spacer()
                }

                if let due = item.dueDate {
                    Text(due, style: .date)
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
            .padding(12)
        }
        .background(.background)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(AuraTheme.hairline, lineWidth: 1))
        .shadow(color: AuraTheme.cardShadow, radius: hovering ? 10 : 5, y: hovering ? 4 : 2)
        .hoverLift()
        .onHover { hovering = $0 }
        .onChange(of: photoItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    item.imageData = data
                }
            }
        }
    }

    private func iconFor(_ status: ItemStatus) -> String {
        switch status {
        case .notStarted: return "circle.dashed"
        case .inProgress: return "clock"
        case .done: return "checkmark"
        }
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
