import SwiftUI
import SwiftData

struct TasksView: View {
    @Query(sort: \Course.createdAt) private var courses: [Course]

    @Query(filter: #Predicate<AuraTask> { !$0.isCompleted && $0.course == nil }, sort: \AuraTask.dueDate)
    private var generalTasks: [AuraTask]

    @Query(filter: #Predicate<AuraTask> { $0.isCompleted }, sort: \AuraTask.completedAt, order: .reverse)
    private var doneTasks: [AuraTask]

    @Environment(\.modelContext) private var context
    @State private var showingDone = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    Text("tasks")
                        .font(AuraTheme.displayFont(34, weight: .regular))
                    Text("organized automatically by subject")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 32)
                .padding(.top, 40)
                .padding(.bottom, 28)

                VStack(alignment: .leading, spacing: AuraTheme.sectionSpacing) {
                    ForEach(courses) { course in
                        TaskBlock(
                            title: course.name,
                            emoji: course.emoji,
                            accentHex: course.accentColorHex,
                            course: course
                        )
                    }

                    TaskBlock(title: "General", emoji: "📌", accentHex: "#DED1D9", course: nil)
                }
                .padding(.horizontal, 32)
                .padding(.bottom, 32)
                .frame(maxWidth: 700, alignment: .leading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AuraTheme.canvasBackground)
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 70) }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        showingDone = true
                    } label: {
                        Label("Done", systemImage: "checkmark.circle")
                    }
                }
            }
            .sheet(isPresented: $showingDone) {
                NavigationStack {
                    List(doneTasks) { task in
                        TaskRow(task: task)
                    }
                    .navigationTitle("Done")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) {
                            Button("Close") { showingDone = false }
                        }
                    }
                }
            }
        }
    }
}

/// A quiet block: title + emoji, thin divider list of tasks, inline add row.
struct TaskBlock: View {
    let title: String
    let emoji: String
    let accentHex: String
    let course: Course?

    @Environment(\.modelContext) private var context
    @State private var newTitle = ""

    @Query private var allActiveTasks: [AuraTask]

    init(title: String, emoji: String, accentHex: String, course: Course?) {
        self.title = title
        self.emoji = emoji
        self.accentHex = accentHex
        self.course = course
        _allActiveTasks = Query(filter: #Predicate<AuraTask> { !$0.isCompleted }, sort: \AuraTask.dueDate)
    }

    var tasksForBlock: [AuraTask] {
        allActiveTasks.filter { $0.course?.id == course?.id }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Text(emoji)
                    .font(.system(size: 15))
                Text(title)
                    .font(.system(size: 15, weight: .medium, design: .serif))
                if !tasksForBlock.isEmpty {
                    Text("\(tasksForBlock.count)")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
            }

            VStack(spacing: 2) {
                ForEach(Array(tasksForBlock.enumerated()), id: \.element.id) { index, task in
                    TaskRow(task: task)
                    if index < tasksForBlock.count - 1 {
                        Divider().opacity(0.4)
                    }
                }

                if !tasksForBlock.isEmpty {
                    Divider().opacity(0.4).padding(.vertical, 4)
                }

                HStack(spacing: 10) {
                    Image(systemName: "plus")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                    TextField("Add task...", text: $newTitle)
                        .textFieldStyle(.plain)
                        .font(.subheadline)
                        .onSubmit { addTask() }
                }
                .padding(.vertical, 6)
            }
            .notionCard()
        }
    }

    private func addTask() {
        let trimmed = newTitle.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        let task = AuraTask(title: trimmed, course: course)
        context.insert(task)
        newTitle = ""
    }
}

struct TaskRow: View {
    @Bindable var task: AuraTask
    @State private var hovering = false
    @State private var showingDatePicker = false

    var isOverdue: Bool {
        guard let due = task.dueDate, !task.isCompleted else { return false }
        return due < Foundation.Calendar.current.startOfDay(for: Date())
    }

    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.6)) {
                    task.isCompleted ? task.markIncomplete() : task.markComplete()
                }
            } label: {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 15))
                    .foregroundStyle(task.isCompleted ? Color.secondary : (isOverdue ? AuraPalette.lightPink : Color.gray.opacity(0.5)))
                    .scaleEffect(task.isCompleted ? 1.1 : 1.0)
            }
            .buttonStyle(.plain)

            VStack(alignment: .leading, spacing: 2) {
                Text(task.title)
                    .font(.subheadline)
                    .strikethrough(task.isCompleted)
                    .foregroundStyle(task.isCompleted ? .tertiary : .primary)
                if let due = task.dueDate {
                    Text(due, style: .date)
                        .font(.caption2)
                        .foregroundStyle(isOverdue ? Color.red.opacity(0.7) : Color.gray.opacity(0.5))
                }
            }
            Spacer()

            Button {
                showingDatePicker = true
            } label: {
                Image(systemName: task.dueDate == nil ? "calendar.badge.plus" : "calendar")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .opacity(hovering || task.dueDate != nil ? 1 : 0)
            }
            .buttonStyle(.plain)
            .popover(isPresented: $showingDatePicker) {
                VStack(spacing: 10) {
                    DatePicker("Due", selection: Binding(
                        get: { task.dueDate ?? Date() },
                        set: { task.dueDate = $0 }
                    ), displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()

                    if task.dueDate != nil {
                        Button("Remove Due Date", role: .destructive) {
                            task.dueDate = nil
                            showingDatePicker = false
                        }
                        .font(.caption)
                    }
                }
                .padding()
                .frame(width: 280)
            }

            if let course = task.course {
                Text(course.emoji)
                    .font(.caption)
                    .opacity(0.6)
            }
        }
        .padding(.vertical, 6)
        .padding(.horizontal, 6)
        .background(hovering ? Color.primary.opacity(0.03) : .clear, in: RoundedRectangle(cornerRadius: 6))
        .onHover { hovering = $0 }
    }
}
