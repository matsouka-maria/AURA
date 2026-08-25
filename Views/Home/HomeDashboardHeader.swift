import SwiftUI
import Combine

/// Curated study/focus quotes — rotates daily so it feels alive without being distracting.
enum AuraQuotes {
    static let all: [String] = [
        "Discipline is choosing between what you want now and what you want most.",
        "Small steps, every day.",
        "You don't have to be perfect, just consistent.",
        "Future you is watching. Make her proud.",
        "Progress, not perfection.",
        "Slow down to speed up.",
        "The comeback is always stronger than the setback.",
        "Do it with intention.",
        "Soft life, sharp mind.",
        "One page at a time.",
        "Rest is productive too.",
        "Trust the process, log the hours."
    ]

    static var todaysQuote: String {
        let day = Foundation.Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 0
        return all[day % all.count]
    }
}

/// Live-updating clock, quietly elegant — updates once a minute (no need for seconds on a study app).
struct LiveClock: View {
    @State private var now = Date()
    private let timer = Timer.publish(every: 30, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(now, style: .time)
                .font(AuraTheme.displayFont(52, weight: .light))
                .monospacedDigit()
            Text(now.formatted(.dateTime.weekday(.wide).month(.wide).day()))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .onReceive(timer) { now = $0 }
    }
}

/// Home dashboard header: clock on one side, today's quote on the other — like a quiet desk widget.
struct HomeDashboardHeader: View {
    var body: some View {
        HStack(alignment: .top) {
            LiveClock()
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(AuraQuotes.todaysQuote)
                    .font(.system(size: 13, weight: .regular, design: .serif))
                    .italic()
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.trailing)
                    .frame(maxWidth: 260)
            }
        }
    }
}
