import Foundation
import SwiftData
import Combine

/// Tracks an active study session. Start when user begins studying a course,
/// stop to log a StudySession into SwiftData for the Analytics dashboard.
@Observable
final class StudyTimerManager {
    static let shared = StudyTimerManager()

    private(set) var isRunning = false
    private(set) var activeCourse: Course?
    private(set) var startTime: Date?
    private(set) var elapsed: TimeInterval = 0

    private var timer: Timer?

    func start(course: Course?) {
        guard !isRunning else { return }
        activeCourse = course
        startTime = Date()
        elapsed = 0
        isRunning = true

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self, let start = self.startTime else { return }
            self.elapsed = Date().timeIntervalSince(start)
        }
    }

    /// Stops the timer and persists a StudySession via the given context.
    @discardableResult
    func stop(context: ModelContext) -> StudySession? {
        guard isRunning, let start = startTime else { return nil }
        timer?.invalidate()
        timer = nil
        isRunning = false

        let duration = Date().timeIntervalSince(start)
        guard duration >= 5 else { // ignore accidental sub-5-second sessions
            reset()
            return nil
        }

        let session = StudySession(startDate: start, durationSeconds: duration, course: activeCourse)
        context.insert(session)
        reset()
        return session
    }

    func cancel() {
        timer?.invalidate()
        timer = nil
        isRunning = false
        reset()
    }

    private func reset() {
        activeCourse = nil
        startTime = nil
        elapsed = 0
    }

    var formattedElapsed: String {
        let h = Int(elapsed) / 3600
        let m = (Int(elapsed) % 3600) / 60
        let s = Int(elapsed) % 60
        return h > 0 ? String(format: "%d:%02d:%02d", h, m, s) : String(format: "%d:%02d", m, s)
    }
}
