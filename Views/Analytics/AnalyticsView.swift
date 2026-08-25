import SwiftUI
import SwiftData
import Charts

enum AnalyticsRange: String, CaseIterable {
    case daily = "Daily", weekly = "Weekly", yearly = "Yearly"
}

struct AnalyticsView: View {
    @Query private var sessions: [StudySession]
    @Query private var courses: [Course]
    @Query private var goals: [StudyGoal]
    @Environment(\.modelContext) private var context

    @State private var range: AnalyticsRange = .weekly
    @State private var dailyGoalMinutes: Double = 60

    var filteredSessions: [StudySession] {
        let cal = Foundation.Calendar.current
        let now = Date()
        switch range {
        case .daily:
            return sessions.filter { cal.isDate($0.startDate, inSameDayAs: now) }
        case .weekly:
            guard let interval = cal.dateInterval(of: .weekOfYear, for: now) else { return [] }
            return sessions.filter { interval.contains($0.startDate) }
        case .yearly:
            guard let interval = cal.dateInterval(of: .year, for: now) else { return [] }
            return sessions.filter { interval.contains($0.startDate) }
        }
    }

    var totalSeconds: TimeInterval {
        filteredSessions.reduce(0) { $0 + $1.durationSeconds }
    }

    var byCourse: [(course: Course, seconds: TimeInterval)] {
        Dictionary(grouping: filteredSessions, by: { $0.course })
            .compactMap { key, value -> (Course, TimeInterval)? in
                guard let course = key else { return nil }
                return (course, value.reduce(0) { $0 + $1.durationSeconds })
            }
            .sorted { $0.1 > $1.1 }
    }

    var overallGoal: StudyGoal? {
        goals.first { $0.course == nil }
    }

    /// Consecutive days (up to today) with at least one logged study session.
    var currentStreak: Int {
        let cal = Foundation.Calendar.current
        let studyDays = Set(sessions.map { cal.startOfDay(for: $0.startDate) })
        var streak = 0
        var day = cal.startOfDay(for: Date())
        while studyDays.contains(day) {
            streak += 1
            guard let prev = cal.date(byAdding: .day, value: -1, to: day) else { break }
            day = prev
        }
        return streak
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AuraTheme.sectionSpacing) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("analytics")
                            .font(AuraTheme.displayFont(34, weight: .regular))
                        Text("track your study habits over time")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    Picker("Range", selection: $range) {
                        ForEach(AnalyticsRange.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                    }
                    .pickerStyle(.segmented)

                    if currentStreak > 0 {
                        HStack(spacing: 10) {
                            Text("🔥")
                                .font(.title2)
                            VStack(alignment: .leading, spacing: 1) {
                                Text("\(currentStreak) day streak")
                                    .font(.subheadline.weight(.semibold))
                                Text("keep it going")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                        }
                        .notionCard(padding: 14)
                    }

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Total Study Time")
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                            .textCase(.uppercase)
                            .tracking(0.5)
                        Text(formatted(totalSeconds))
                            .font(AuraTheme.displayFont(36, weight: .medium))

                        if let goal = overallGoal, range == .daily {
                            ProgressView(value: min(totalSeconds / goal.targetSecondsPerDay, 1))
                                .tint(.secondary)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .notionCard()

                    // Daily study goal — lives here now, right next to the numbers it affects.
                    VStack(alignment: .leading, spacing: 10) {
                        Text("daily goal")
                            .font(.system(size: 15, weight: .medium, design: .serif))
                            .foregroundStyle(.secondary)
                        Slider(value: $dailyGoalMinutes, in: 15...1440, step: 15)
                            .tint(.primary.opacity(0.7))
                            .onChange(of: dailyGoalMinutes) { _, newValue in
                                updateGoal(minutes: newValue)
                            }
                        Text(goalLabel)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .notionCard()

                    if !byCourse.isEmpty {
                        VStack(alignment: .leading, spacing: 14) {
                            Text("by course")
                                .font(.system(size: 15, weight: .medium, design: .serif))
                                .foregroundStyle(.secondary)

                            Chart(byCourse, id: \.course.id) { entry in
                                BarMark(
                                    x: .value("Time", entry.seconds / 3600),
                                    y: .value("Course", entry.course.name)
                                )
                                .foregroundStyle(Color(hex: entry.course.accentColorHex).opacity(0.7))
                                .cornerRadius(6)
                            }
                            .frame(height: CGFloat(byCourse.count * 40 + 20))
                        }
                        .notionCard()
                    } else {
                        ContentUnavailableView("No study sessions yet", systemImage: "chart.bar")
                            .notionCard()
                    }
                }
                .padding(32)
                .frame(maxWidth: 700)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AuraTheme.canvasBackground)
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 70) }
            .onAppear {
                if let existing = goals.first(where: { $0.course == nil }) {
                    dailyGoalMinutes = existing.targetSecondsPerDay / 60
                }
            }
        }
    }

    private var goalLabel: String {
        let total = Int(dailyGoalMinutes)
        let h = total / 60
        let m = total % 60
        return h > 0 ? "\(h)h \(m)m / day" : "\(m) minutes / day"
    }

    private func updateGoal(minutes: Double) {
        if let existing = goals.first(where: { $0.course == nil }) {
            existing.targetSecondsPerDay = minutes * 60
        } else {
            let goal = StudyGoal(targetSecondsPerDay: minutes * 60)
            context.insert(goal)
        }
    }

    private func formatted(_ seconds: TimeInterval) -> String {
        let h = Int(seconds) / 3600
        let m = (Int(seconds) % 3600) / 60
        return "\(h)h \(m)m"
    }
}
