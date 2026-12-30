import SwiftUI

struct ShortcutsGuideView: View {
    @EnvironmentObject private var store: WinsStore
    @Environment(\.openURL) private var openURL

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(store.lang == .vi ? "Tự động đổi Hình nền khóa" : "Auto-Update Lock Screen")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(.white)
                    Text(store.lang == .vi
                         ? "Làm đúng 1 lần duy nhất (1 phút) trong app Phím tắt của Apple để màn hình khóa tự cập nhật mỗi sáng và ngay khi bạn đóng app 4Wins."
                         : "One-time 1-minute setup in Apple Shortcuts so your Lock Screen updates every morning and whenever you close 4Wins.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.68))
                }

                stepCard(
                    number: "1",
                    color: "#A78BFA",
                    title: store.lang == .vi ? "Tạo Phím tắt tên \"4Wins Wallpaper\"" : "Create Shortcut \"4Wins Wallpaper\"",
                    bullets: store.lang == .vi ? [
                        "Mở app Phím tắt (Shortcuts) → bấm dấu + để tạo mới, đặt tên: 4Wins Wallpaper.",
                        "Thêm tác vụ 1: tìm \"4Wins\" → chọn \"Get 4Wins Lock Screen Wallpaper\".",
                        "Thêm tác vụ 2: tìm \"Đặt ảnh hình nền\" (Set Wallpaper Photo) → chọn bộ Hình nền khóa của bạn.",
                        "Bấm mũi tên (>) cạnh lệnh Đặt ảnh hình nền → TẮT \"Hiển thị bản xem trước\" và TẮT \"Cắt theo chủ thể\"."
                    ] : [
                        "Open Apple Shortcuts → tap + and name it: 4Wins Wallpaper.",
                        "Add Action 1: search \"4Wins\" → pick \"Get 4Wins Lock Screen Wallpaper\".",
                        "Add Action 2: search \"Set Wallpaper Photo\" → pick your Lock Screen wallpaper slot.",
                        "Tap the arrow (>) on Set Wallpaper Photo → turn OFF \"Show Preview\" and OFF \"Crop to Subject\"."
                    ]
                )

                stepCard(
                    number: "2",
                    color: "#34D399",
                    title: store.lang == .vi ? "Tự động hóa #1: Mỗi sáng 6:00" : "Automation #1: Every Morning 6:00 AM",
                    bullets: store.lang == .vi ? [
                        "Chuyển sang tab Tự động hóa (Automation) → bấm +.",
                        "Chọn Thời gian trong ngày → 06:00 → Hằng ngày → chọn \"Chạy ngay lập tức\".",
                        "Chọn chạy Phím tắt \"4Wins Wallpaper\"."
                    ] : [
                        "Open the Automation tab → tap +.",
                        "Choose Time of Day → 6:00 AM → Daily → select \"Run Immediately\".",
                        "Choose Run Shortcut → \"4Wins Wallpaper\"."
                    ]
                )

                stepCard(
                    number: "3",
                    color: "#FBBF24",
                    title: store.lang == .vi ? "Tự động hóa #2: Khi đóng app 4Wins" : "Automation #2: When 4Wins Closes",
                    bullets: store.lang == .vi ? [
                        "Tab Tự động hóa → bấm + → chọn Ứng dụng (App).",
                        "Chọn 4Wins → tick \"Được đóng lại\" (Is Closed) → chọn \"Chạy ngay lập tức\".",
                        "Chọn chạy Phím tắt \"4Wins Wallpaper\". Từ giờ mỗi lần tick xong vuốt thoát app là hình nền tự đổi!"
                    ] : [
                        "Automation tab → tap + → choose App.",
                        "Pick 4Wins → check \"Is Closed\" → select \"Run Immediately\".",
                        "Choose Run Shortcut → \"4Wins Wallpaper\". Every time you tick a Win and close the app, your Lock Screen refreshes!"
                    ]
                )

                Button {
                    if let url = URL(string: "shortcuts://") {
                        openURL(url)
                    }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: "arrow.up.forward.app.fill")
                        Text(store.lang == .vi ? "Mở ứng dụng Phím tắt (Shortcuts)" : "Open Apple Shortcuts App")
                            .font(.subheadline.weight(.bold))
                    }
                    .foregroundStyle(Color(hex: "#09090B"))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
            }
            .padding(16)
            .padding(.bottom, 32)
        }
        .background(Palette.oledBackground.ignoresSafeArea())
    }

    private func stepCard(number: String, color: String, title: String, bullets: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 10) {
                Text(number)
                    .font(.caption.weight(.black))
                    .foregroundStyle(Color(hex: "#09090B"))
                    .frame(width: 24, height: 24)
                    .background(Color(hex: color), in: Circle())

                Text(title)
                    .font(.subheadline.weight(.bold))
                    .foregroundStyle(.white)
            }

            VStack(alignment: .leading, spacing: 7) {
                ForEach(bullets, id: \.self) { line in
                    HStack(alignment: .top, spacing: 8) {
                        Text("•")
                            .foregroundStyle(Color(hex: color))
                        Text(line)
                            .font(.caption)
                            .foregroundStyle(.white.opacity(0.8))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.cardSurface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Palette.borderSubtle, lineWidth: 1))
    }
}
