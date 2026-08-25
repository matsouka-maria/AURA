import SwiftUI
import SwiftData

@main
struct AuraApp: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Course.self, CourseItem.self, Canvas.self,
            AuraTask.self, CalendarEvent.self,
            StudySession.self, StudyGoal.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    @AppStorage("appearanceMode") private var appearanceMode: String = AppearanceMode.system.rawValue

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .preferredColorScheme(colorScheme)
        }
        .modelContainer(sharedModelContainer)
    }
    private var colorScheme: ColorScheme? {
        switch AppearanceMode(rawValue: appearanceMode) ?? .system {
        case .light: return .light
        case .dark: return .dark
        case .system: return nil
        }
    }
}
