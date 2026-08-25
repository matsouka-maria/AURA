import SwiftUI
import PhotosUI

/// Persists the Home screen's top banner image as base64 in UserDefaults —
/// simple, no SwiftData model needed for a single global image.
enum HomeBannerStore {
    private static let key = "auraHomeBannerBase64"

    static func load() -> Data? {
        guard let b64 = UserDefaults.standard.string(forKey: key) else { return nil }
        return Data(base64Encoded: b64)
    }

    static func save(_ data: Data) {
        UserDefaults.standard.set(data.base64EncodedString(), forKey: key)
    }

    static func clear() {
        UserDefaults.standard.removeObject(forKey: key)
    }
}

/// Tappable hero banner at the top of Home — quiet placeholder until an image is set.
struct HomeBannerView: View {
    @State private var bannerData: Data?
    @State private var photoItem: PhotosPickerItem?

    var body: some View {
        PhotosPicker(selection: $photoItem, matching: .images) {
            ZStack {
                if let data = bannerData, let img = platformImage(data) {
                    img
                        .resizable()
                        .scaledToFill()
                        .frame(height: 280)
                        .clipped()
                } else {
                    RoundedRectangle(cornerRadius: AuraTheme.cornerRadius)
                        .fill(.background)
                        .overlay(
                            RoundedRectangle(cornerRadius: AuraTheme.cornerRadius)
                                .strokeBorder(style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                                .foregroundStyle(.quaternary)
                        )
                        .overlay(
                            VStack(spacing: 6) {
                                Image(systemName: "photo")
                                    .font(.system(size: 20, weight: .light))
                                Text("Add a banner")
                                    .font(.caption)
                            }
                            .foregroundStyle(.tertiary)
                        )
                        .frame(height: 280)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius))
        }
        .buttonStyle(.plain)
        .onAppear { bannerData = HomeBannerStore.load() }
        .onChange(of: photoItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    HomeBannerStore.save(data)
                    bannerData = data
                }
            }
        }
    }

    private func platformImage(_ data: Data) -> Image? {
        #if os(macOS)
        guard let img = NSImage(data: data) else { return nil }
        return Image(nsImage: img)
        #else
        guard let img = UIImage(data: data) else { return nil }
        return Image(uiImage: img)
        #endif
    }
}
