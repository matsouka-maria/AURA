import SwiftUI

enum AuraSection: String, CaseIterable, Identifiable {
    case courses = "Courses", calendar = "Calendar", tasks = "Tasks", analytics = "Analytics", settings = "Settings"
    var id: String { rawValue }
    var icon: String {
        switch self {
        case .courses: return "square.grid.2x2.fill"
        case .calendar: return "calendar"
        case .tasks: return "checklist"
        case .analytics: return "chart.bar.xaxis"
        case .settings: return "gearshape.fill"
        }
    }
}

struct RootTabView: View {
    @State private var selection: AuraSection = .courses
    @State private var showingSearch = false
    @AppStorage("hasOnboarded") private var hasOnboarded: Bool = false

    var body: some View {
        Group {
            if !hasOnboarded {
                OnboardingView()
                    .transition(.opacity)
            } else {
                mainContent
            }
        }
        .animation(.easeInOut(duration: 0.4), value: hasOnboarded)
    }

    private var mainContent: some View {
        ZStack(alignment: .bottom) {
            view(for: selection)
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            LiquidTabBar(selection: $selection)
                .padding(.bottom, 14)
        }
        .onAppear {
            NotificationManager.requestPermission()
            NotificationManager.scheduleDailyGoalReminder()
        }
        .sheet(isPresented: $showingSearch) {
            GlobalSearchView()
        }
        #if os(macOS)
        .background(
            Button("") { showingSearch = true }
                .keyboardShortcut("f", modifiers: .command)
                .hidden()
        )
        #endif
    }

    @ViewBuilder
    private func view(for section: AuraSection) -> some View {
        switch section {
        case .courses: HomeView()
        case .calendar: CalendarView()
        case .tasks: TasksView()
        case .analytics: AnalyticsView()
        case .settings: SettingsView()
        }
    }
}
