import SwiftUI

struct OnboardingPage: Identifiable {
    let id = UUID()
    let emoji: String
    let title: String
    let subtitle: String
}

struct OnboardingView: View {
    @AppStorage("hasOnboarded") private var hasOnboarded: Bool = false
    @State private var pageIndex = 0

    let pages: [OnboardingPage] = [
        OnboardingPage(emoji: "🌸", title: "welcome to aura", subtitle: "your whole study life, organized softly in one place."),
        OnboardingPage(emoji: "📚", title: "every course, one page", subtitle: "chapters, exercises, textbooks, problem sets — tracked automatically."),
        OnboardingPage(emoji: "🖊️", title: "handwrite, your way", subtitle: "unlimited notebooks and whiteboards with full Apple Pencil support."),
        OnboardingPage(emoji: "✨", title: "let's get started", subtitle: "add your first course and make this space yours.")
    ]

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $pageIndex) {
                ForEach(Array(pages.enumerated()), id: \.element.id) { index, page in
                    VStack(spacing: 20) {
                        Spacer()
                        Text(page.emoji)
                            .font(.system(size: 64))
                        Text(page.title)
                            .font(AuraTheme.displayFont(30, weight: .medium))
                            .multilineTextAlignment(.center)
                        Text(page.subtitle)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 340)
                        Spacer()
                        Spacer()
                    }
                    .padding()
                    .tag(index)
                }
            }
            #if os(iOS)
            .tabViewStyle(.page(indexDisplayMode: .never))
            #endif
            .animation(.easeInOut, value: pageIndex)

            HStack(spacing: 8) {
                ForEach(0..<pages.count, id: \.self) { i in
                    Capsule()
                        .fill(i == pageIndex ? Color.primary.opacity(0.7) : Color.primary.opacity(0.15))
                        .frame(width: i == pageIndex ? 20 : 6, height: 6)
                        .animation(.spring(response: 0.3), value: pageIndex)
                }
            }
            .padding(.bottom, 24)

            Button {
                if pageIndex < pages.count - 1 {
                    withAnimation { pageIndex += 1 }
                } else {
                    withAnimation { hasOnboarded = true }
                }
            } label: {
                Text(pageIndex < pages.count - 1 ? "Continue" : "Get Started")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(.primary.opacity(0.9), in: RoundedRectangle(cornerRadius: 14))
                    .foregroundStyle(.background)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
        .background(AuraTheme.canvasBackground)
    }
}
