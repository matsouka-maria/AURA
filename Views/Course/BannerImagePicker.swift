import SwiftUI
import PhotosUI

/// Lets the user pick/replace a course's banner image (stored as Data in Course.bannerImageData).
struct BannerImagePicker: View {
    @Bindable var course: Course
    @State private var selectedItem: PhotosPickerItem?

    var body: some View {
        PhotosPicker(selection: $selectedItem, matching: .images) {
            ZStack(alignment: .bottomTrailing) {
                bannerContent
                    .frame(height: 130)
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: AuraTheme.cornerRadius))

                Image(systemName: "camera.fill")
                    .padding(8)
                    .background(.thinMaterial, in: Circle())
                    .padding(10)
            }
        }
        .buttonStyle(.plain)
        .hoverLift()
        .onChange(of: selectedItem) { _, newItem in
            Task {
                if let data = try? await newItem?.loadTransferable(type: Data.self) {
                    course.bannerImageData = data
                }
            }
        }
    }

    @ViewBuilder
    private var bannerContent: some View {
        if let data = course.bannerImageData, let img = platformImage(data) {
            img
                .resizable()
                .scaledToFill()
        } else {
            Rectangle()
                .fill(Color(hex: course.accentColorHex).gradient)
                .overlay(Text(course.emoji).font(.system(size: 40)))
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
