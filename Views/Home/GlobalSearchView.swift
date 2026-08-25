import SwiftUI
import SwiftData

struct GlobalSearchResult: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let course: Course?
    let destination: GlobalSearchDestination
}

enum GlobalSearchDestination {
    case course(Course)
    case courseItem(CourseItem, Course)
    case task(AuraTask)
}

struct GlobalSearchView: View {
    @Query private var courses: [Course]
    @Query private var tasks: [AuraTask]
    @Environment(\.dismiss) private var dismiss

    @State private var query = ""
    @State private var navigateToCourse: Course?

    var results: [GlobalSearchResult] {
        guard query.count >= 2 else { return [] }
        var out: [GlobalSearchResult] = []

        for course in courses {
            if course.name.localizedCaseInsensitiveContains(query) {
                out.append(GlobalSearchResult(title: course.name, subtitle: "Course", icon: "book", course: course, destination: .course(course)))
            }
            for item in course.items where item.title.localizedCaseInsensitiveContains(query) {
                out.append(GlobalSearchResult(title: item.title, subtitle: "\(item.databaseType.rawValue) · \(course.name)", icon: item.databaseType.icon, course: course, destination: .courseItem(item, course)))
            }
        }

        for task in tasks where !task.isCompleted && task.title.localizedCaseInsensitiveContains(query) {
            out.append(GlobalSearchResult(title: task.title, subtitle: task.course?.name ?? "General task", icon: "checklist", course: task.course, destination: .task(task)))
        }

        return out
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundStyle(.tertiary)
                    TextField("Search everything...", text: $query)
                        .textFieldStyle(.plain)
                        .font(.body)
                }
                .padding(14)
                .background(.background, in: RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).stroke(AuraTheme.hairline, lineWidth: 1))
                .padding()

                if query.count < 2 {
                    Spacer()
                    Text("Search courses, chapters, exercises, and tasks")
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                    Spacer()
                } else if results.isEmpty {
                    Spacer()
                    Text("No results for \"\(query)\"")
                        .font(.subheadline)
                        .foregroundStyle(.tertiary)
                    Spacer()
                } else {
                    List(results) { result in
                        Button {
                            handle(result)
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: result.icon)
                                    .foregroundStyle(result.course.map { Color(hex: $0.accentColorHex) } ?? .secondary)
                                    .frame(width: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(result.title)
                                        .font(.subheadline)
                                    Text(result.subtitle)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("Search")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") { dismiss() }
                }
            }
            .navigationDestination(item: $navigateToCourse) { course in
                CoursePageView(course: course)
            }
        }
    }

    private func handle(_ result: GlobalSearchResult) {
        switch result.destination {
        case .course(let course):
            navigateToCourse = course
        case .courseItem(_, let course):
            navigateToCourse = course
        case .task:
            dismiss() // tasks live in the Tasks tab; just close search
        }
    }
}
