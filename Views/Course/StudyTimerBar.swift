import SwiftUI
import SwiftData

/// Floating start/stop control for logging study time on a course.
/// Drop this into CoursePageView.
struct StudyTimerBar: View {
    let course: Course
    @Environment(\.modelContext) private var context
    @Bindable var timer: StudyTimerManager = .shared

    var isActiveForThisCourse: Bool {
        timer.isRunning && timer.activeCourse?.id == course.id
    }

    var body: some View {
        HStack(spacing: 12) {
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { toggle() }
            } label: {
                Image(systemName: isActiveForThisCourse ? "pause.circle.fill" : "play.circle.fill")
                    .font(.system(size: 30))
                    .foregroundStyle(isActiveForThisCourse ? AuraPalette.lightPink : AuraPalette.lightGreen)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)

            if isActiveForThisCourse {
                VStack(alignment: .leading, spacing: 1) {
                    Text(timer.formattedElapsed)
                        .font(.system(.body, design: .monospaced).weight(.semibold))
                    Text("studying \(course.name)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } else if timer.isRunning {
                Text("Studying \(timer.activeCourse?.name ?? "another course") — tap to switch here")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                Text("Start a study session")
                    .font(.subheadline.weight(.medium))
            }

            Spacer()

            Button {
                toggle()
            } label: {
                Text(isActiveForThisCourse ? "Stop" : "Start")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(isActiveForThisCourse ? AuraPalette.lightPink : AuraPalette.lightGreen, in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    private func toggle() {
        if isActiveForThisCourse {
            timer.stop(context: context)
        } else {
            if timer.isRunning {
                timer.stop(context: context) // auto-stop previous course session
            }
            timer.start(course: course)
        }
    }
}
