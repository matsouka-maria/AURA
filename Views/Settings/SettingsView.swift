import SwiftUI
import SwiftData

struct SettingsView: View {
    @AppStorage("appearanceMode") private var appearanceMode: String = AppearanceMode.system.rawValue
    @AppStorage("hasOnboarded") private var hasOnboarded: Bool = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: AuraTheme.sectionSpacing) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("settings")
                            .font(AuraTheme.displayFont(34, weight: .regular))
                        Text("make aura yours")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 12) {
                        Text("appearance")
                            .font(.system(size: 15, weight: .medium, design: .serif))
                            .foregroundStyle(.secondary)
                        Picker("Mode", selection: $appearanceMode) {
                            Text("System").tag(AppearanceMode.system.rawValue)
                            Text("Light").tag(AppearanceMode.light.rawValue)
                            Text("Dark").tag(AppearanceMode.dark.rawValue)
                        }
                        .pickerStyle(.segmented)
                    }
                    .notionCard()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("home")
                            .font(.system(size: 15, weight: .medium, design: .serif))
                            .foregroundStyle(.secondary)
                        Button {
                            HomeBannerStore.clear()
                        } label: {
                            HStack {
                                Text("Change Home Banner")
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .buttonStyle(.plain)
                        .font(.subheadline)
                    }
                    .notionCard()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("notifications")
                            .font(.system(size: 15, weight: .medium, design: .serif))
                            .foregroundStyle(.secondary)
                        Text("Daily goal reminders are managed in your device's Settings app under Notifications > Aura.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .notionCard()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("about")
                            .font(.system(size: 15, weight: .medium, design: .serif))
                            .foregroundStyle(.secondary)
                        Button {
                            hasOnboarded = false
                        } label: {
                            HStack {
                                Text("Replay Welcome Tour")
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundStyle(.tertiary)
                            }
                        }
                        .buttonStyle(.plain)
                        .font(.subheadline)
                    }
                    .notionCard()
                }
                .padding(32)
                .frame(maxWidth: 700)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(AuraTheme.canvasBackground)
            .safeAreaInset(edge: .bottom) { Color.clear.frame(height: 70) }
        }
    }
}
