import PhotosUI
import SwiftUI

struct LockScreenStudioView: View {
    @EnvironmentObject private var store: WinsStore
    @Environment(\.openURL) private var openURL

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var showNotificationsPreview: Bool = false
    @State private var toastMessage: String?
    @State private var isExporting: Bool = false
    @State private var photoSaver = PhotoSaver()

    private let previewScale: CGFloat = 0.62

    var body: some View {
        ZStack(alignment: .top) {
            Palette.oledBackground.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    headerSection
                    lockScreenMockup
                    actionButtonsRow
                    controlsPanel
                }
                .padding(.horizontal, 16)
                .padding(.top, 10)
                .padding(.bottom, 40)
            }

            if let msg = toastMessage {
                Text(msg)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 9)
                    .background(Color(hex: "#1E1E28"), in: Capsule())
                    .overlay(Capsule().stroke(Color(hex: "#34D399").opacity(0.65), lineWidth: 1))
                    .padding(.top, 10)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .task(id: selectedPhotoItem) {
            guard let item = selectedPhotoItem else { return }
            if let data = try? await item.loadTransferable(type: Data.self) {
                store.setCustomBackdrop(data: data)
                showToast(store.lang == .vi ? "Đã cập nhật ảnh nền!" : "Custom backdrop applied!")
            }
        }
    }

    private var headerSection: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(store.lang == .vi ? "Studio Màn hình khóa" : "Lock Screen Studio")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
                Text(store.lang == .vi ? "Xem trước tỷ lệ thật & xuất PNG 1179×2556" : "Live safe-zone preview & 1179×2556 PNG export")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.55))
            }
            Spacer()
        }
    }

    private var lockScreenMockup: some View {
        let previewW = 393 * previewScale
        let previewH = 852 * previewScale

        return ZStack {
            WallpaperCanvasView(
                state: store.state,
                customBackdrop: store.customBackdropImage,
                isExport: false
            )
            .overlay(alignment: .top) {
                // Realistic simulated iOS Lock Screen clock (excluded from PNG export!)
                VStack(spacing: 4) {
                    Capsule()
                        .fill(Color.black)
                        .frame(width: 112, height: 30)
                        .padding(.top, 12)

                    Text(DateKey.lockScreenDate(for: Date(), lang: store.lang))
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.92))
                        .padding(.top, 26)

                    Text("11:19")
                        .font(.system(size: 86, weight: .bold, design: .rounded).monospacedDigit())
                        .foregroundStyle(.white)
                        .padding(.top, -8)
                }
            }
            .overlay(alignment: .bottom) {
                VStack(spacing: 14) {
                    if showNotificationsPreview {
                        VStack(spacing: 6) {
                            fakeNotificationBanner(title: "Messages", body: "Ready for tomorrow's morning run?")
                            fakeNotificationBanner(title: "Calendar", body: "Deep Work Block · 09:00 AM")
                        }
                        .padding(.horizontal, 16)
                    }

                    HStack {
                        Image(systemName: "flashlight.off.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(.white)
                            .frame(width: 48, height: 48)
                            .background(.ultraThinMaterial, in: Circle())
                        Spacer()
                        Image(systemName: "camera.fill")
                            .font(.system(size: 18))
                            .foregroundStyle(.white)
                            .frame(width: 48, height: 48)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    .padding(.horizontal, 42)

                    Capsule()
                        .fill(Color.white.opacity(0.85))
                        .frame(width: 134, height: 5)
                        .padding(.bottom, 8)
                }
            }
            .scaleEffect(previewScale)
            .frame(width: previewW, height: previewH)
            .clipShape(RoundedRectangle(cornerRadius: 34, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 34, style: .continuous)
                    .stroke(Color.white.opacity(0.22), lineWidth: 2)
            )
            .shadow(color: .black.opacity(0.6), radius: 22, y: 10)
        }
        .frame(maxWidth: .infinity)
    }

    private func fakeNotificationBanner(title: String, body: String) -> some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.white.opacity(0.25))
                .frame(width: 30, height: 30)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(.white)
                Text(body)
                    .font(.system(size: 11))
                    .foregroundStyle(.white.opacity(0.8))
            }
            Spacer()
        }
        .padding(11)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private var actionButtonsRow: some View {
        VStack(spacing: 10) {
            Button {
                exportWallpaperToPhotos()
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: isExporting ? "hourglass" : "square.and.arrow.down.fill")
                    Text(store.lang == .vi ? "Lưu ảnh hình nền PNG vào Ảnh" : "Save Wallpaper PNG to Photos")
                        .font(.subheadline.weight(.bold))
                }
                .foregroundStyle(Color(hex: "#09090B"))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .disabled(isExporting)

            Button {
                if let url = URL(string: "shortcuts://run-shortcut?name=4Wins%20Wallpaper") {
                    openURL(url)
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "bolt.fill")
                    Text(store.lang == .vi ? "Chạy Shortcut \"4Wins Wallpaper\" ngay" : "Run \"4Wins Wallpaper\" Shortcut Now")
                        .font(.subheadline.weight(.semibold))
                }
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 13)
                .background(Color(hex: "#8B5CF6").opacity(0.25), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color(hex: "#A78BFA").opacity(0.55), lineWidth: 1)
                )
            }
        }
    }

    private var controlsPanel: some View {
        VStack(alignment: .leading, spacing: 18) {
            // Preset picker
            VStack(alignment: .leading, spacing: 8) {
                sectionTitle(store.lang == .vi ? "BỐ CỤC HÌNH NỀN" : "WALLPAPER PRESET")
                ForEach(WallpaperPreset.allCases) { preset in
                    let active = store.state.wallpaperConfig.preset == preset
                    Button {
                        store.state.wallpaperConfig.preset = preset
                        Haptics.light()
                    } label: {
                        HStack {
                            Text(preset.label(store.lang))
                                .font(.subheadline.weight(active ? .bold : .medium))
                                .foregroundStyle(.white)
                            Spacer()
                            Image(systemName: active ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(active ? Color(hex: "#A78BFA") : .white.opacity(0.3))
                        }
                        .padding(12)
                        .background(
                            active ? Color(hex: "#A78BFA").opacity(0.18) : Palette.elevatedSurface,
                            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }

            // Backdrop selector + PhotosPicker
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    sectionTitle(store.lang == .vi ? "ẢNH NỀN" : "BACKDROP")
                    Spacer()
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Label(store.lang == .vi ? "Chọn ảnh từ máy" : "Pick Photo", systemImage: "photo.on.rectangle.angled")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color(hex: "#A78BFA"))
                    }
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(BackdropStyle.allCases) { style in
                            if style == .customPhoto && store.customBackdropImage == nil {
                                EmptyView()
                            } else {
                                let active = store.state.wallpaperConfig.backdrop == style
                                Button {
                                    store.state.wallpaperConfig.backdrop = style
                                    Haptics.light()
                                } label: {
                                    Text(style.label(store.lang))
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(active ? Color(hex: "#09090B") : .white)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(
                                            active ? Color.white : Palette.elevatedSurface,
                                            in: Capsule()
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
            }

            // Sliders
            VStack(spacing: 12) {
                sliderControl(
                    title: store.lang == .vi ? "Độ mờ nền thẻ" : "Card Glass Opacity",
                    valueText: "\(Int(store.state.wallpaperConfig.cardOpacity * 100))%",
                    value: $store.state.wallpaperConfig.cardOpacity,
                    range: 0.40...0.95
                )
                sliderControl(
                    title: store.lang == .vi ? "Làm tối ảnh nền" : "Background Dimmer",
                    valueText: "\(Int(store.state.wallpaperConfig.backgroundDimmer * 100))%",
                    value: $store.state.wallpaperConfig.backgroundDimmer,
                    range: 0.0...0.75
                )
                sliderControl(
                    title: store.lang == .vi ? "Khoảng cách dưới đồng hồ (Safe Zone)" : "Clock Safe Zone Top Offset",
                    valueText: "\(Int(store.state.wallpaperConfig.safeZoneTopPercent * 100))%",
                    value: $store.state.wallpaperConfig.safeZoneTopPercent,
                    range: 0.22...0.36
                )
            }

            // Style & Layout pickers
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    sectionTitle(store.lang == .vi ? "MÀU SẮC" : "COLOR STYLE")
                    Picker("", selection: $store.state.wallpaperConfig.colorMode) {
                        Text(store.lang == .vi ? "Đa màu" : "Accents").tag(WallpaperColorMode.pillarAccents)
                        Text(store.lang == .vi ? "Đơn sắc" : "Mono").tag(WallpaperColorMode.monochromeGlass)
                    }
                    .pickerStyle(.segmented)
                }

                VStack(alignment: .leading, spacing: 6) {
                    sectionTitle(store.lang == .vi ? "THẺ 4 WINS" : "4 WINS LAYOUT")
                    Picker("", selection: $store.state.wallpaperConfig.cardsLayout) {
                        Text("4 Rows").tag(WallpaperCardsLayout.fourRows)
                        Text("2×2").tag(WallpaperCardsLayout.twoByTwo)
                    }
                    .pickerStyle(.segmented)
                }
            }

            // Visibility toggles
            VStack(spacing: 10) {
                Toggle(store.lang == .vi ? "Hiện Tiến độ năm" : "Show Year Progress", isOn: $store.state.wallpaperConfig.showYearProgress)
                Toggle(store.lang == .vi ? "Hiện Tiêu điểm hôm nay" : "Show Daily Intention", isOn: $store.state.wallpaperConfig.showDailyIntention)
                Toggle(store.lang == .vi ? "Hiện mô tả chi tiết" : "Show Win Subtitles", isOn: $store.state.wallpaperConfig.showSubtitles)
                Toggle(store.lang == .vi ? "Xem thử Thông báo iOS đè lên" : "Preview iOS Notifications Overlay", isOn: $showNotificationsPreview)
            }
            .font(.subheadline)
            .tint(Color(hex: "#A78BFA"))
        }
        .padding(16)
        .background(Palette.cardSurface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Palette.borderSubtle, lineWidth: 1))
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.caption2.weight(.bold))
            .tracking(0.8)
            .foregroundStyle(.white.opacity(0.5))
    }

    private func sliderControl(title: String, valueText: String, value: Binding<Double>, range: ClosedRange<Double>) -> some View {
        VStack(spacing: 4) {
            HStack {
                Text(title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.white.opacity(0.8))
                Spacer()
                Text(valueText)
                    .font(.caption.weight(.bold).monospacedDigit())
                    .foregroundStyle(Color(hex: "#A78BFA"))
            }
            Slider(value: value, in: range)
                .tint(Color(hex: "#A78BFA"))
        }
    }

    private func exportWallpaperToPhotos() {
        isExporting = true
        guard let image = WallpaperRenderer.renderUIImage(
            state: store.state,
            customBackdrop: store.customBackdropImage
        ) else {
            isExporting = false
            showToast(store.lang == .vi ? "Lỗi xuất ảnh PNG" : "Failed to render PNG")
            return
        }

        photoSaver.save(image: image) { result in
            DispatchQueue.main.async {
                isExporting = false
                switch result {
                case .success:
                    Haptics.perfectDay()
                    showToast(store.lang == .vi ? "Đã lưu PNG 1179×2556 vào Ảnh!" : "Saved 1179×2556 PNG to Photos!")
                case .failure(let error):
                    showToast(error.localizedDescription)
                }
            }
        }
    }

    private func showToast(_ text: String) {
        withAnimation { toastMessage = text }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.6) {
            withAnimation { toastMessage = nil }
        }
    }
}
